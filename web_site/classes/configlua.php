<?php
if(!defined('INITIALIZED'))
	exit;

class ConfigLUA extends Errors // NOT SAFE CLASS, LUA CONFIG CAN BE EXECUTED AS PHP CODE
{
	private $config = array();

	private $environmentKeys = array(
		'worldType' => 'GAME_WORLD_TYPE',
		'publicHost' => 'GAME_PUBLIC_HOST',
		'clientVersionMin' => 'GAME_CLIENT_VERSION_MIN',
		'clientVersionMax' => 'GAME_CLIENT_VERSION_MAX',
		'clientVersionStr' => 'GAME_CLIENT_VERSION_STR',
		'hotkeyAimbotEnabled' => 'GAME_HOTKEY_AIMBOT_ENABLED',
		'protectionLevel' => 'GAME_PROTECTION_LEVEL',
		'killsToRedSkull' => 'GAME_KILLS_TO_RED_SKULL',
		'killsToBlackSkull' => 'GAME_KILLS_TO_BLACK_SKULL',
		'pzLocked' => 'GAME_PZ_LOCKED',
		'removeChargesFromRunes' => 'GAME_REMOVE_CHARGES_FROM_RUNES',
		'timeToDecreaseFrags' => 'GAME_TIME_TO_DECREASE_FRAGS',
		'whiteSkullTime' => 'GAME_WHITE_SKULL_TIME',
		'stairJumpExhaustion' => 'GAME_STAIR_JUMP_EXHAUSTION',
		'experienceByKillingPlayers' => 'GAME_EXPERIENCE_BY_KILLING_PLAYERS',
		'expFromPlayersLevelRange' => 'GAME_EXP_FROM_PLAYERS_LEVEL_RANGE',
		'freeDepotLimit' => 'GAME_FREE_DEPOT_LIMIT',
		'premiumDepotLimit' => 'GAME_PREMIUM_DEPOT_LIMIT',
		'depotBoxes' => 'GAME_DEPOT_BOXES',
		'storeImagesUrl' => 'GAME_STORE_IMAGES_URL',
		'storeCoinsPacketSize' => 'GAME_STORE_COINS_PACKET_SIZE',
		'ip' => 'GAME_IP',
		'bindOnlyGlobalAddress' => 'GAME_BIND_ONLY_GLOBAL_ADDRESS',
		'loginProtocolPort' => 'GAME_LOGIN_PORT',
		'gameProtocolPort' => 'GAME_PROTOCOL_PORT',
		'statusProtocolPort' => 'GAME_STATUS_PORT',
		'maxPlayers' => 'GAME_MAX_PLAYERS',
		'motd' => 'GAME_MOTD',
		'onePlayerOnlinePerAccount' => 'GAME_ONE_PLAYER_ONLINE_PER_ACCOUNT',
		'allowClones' => 'GAME_ALLOW_CLONES',
		'serverName' => 'GAME_SERVER_NAME',
		'statusTimeout' => 'GAME_STATUS_TIMEOUT',
		'replaceKickOnLogin' => 'GAME_REPLACE_KICK_ON_LOGIN',
		'maxPacketsPerSecond' => 'GAME_MAX_PACKETS_PER_SECOND',
		'enableLiveCasting' => 'GAME_ENABLE_LIVE_CASTING',
		'liveCastPort' => 'GAME_CAST_PORT',
		'deathLosePercent' => 'GAME_DEATH_LOSE_PERCENT',
		'housePriceEachSQM' => 'GAME_HOUSE_PRICE_EACH_SQM',
		'houseRentPeriod' => 'GAME_HOUSE_RENT_PERIOD',
		'timeBetweenActions' => 'GAME_TIME_BETWEEN_ACTIONS',
		'timeBetweenExActions' => 'GAME_TIME_BETWEEN_EX_ACTIONS',
		'mapName' => 'GAME_MAP_NAME',
		'mapAuthor' => 'GAME_MAP_AUTHOR',
		'marketOfferDuration' => 'GAME_MARKET_OFFER_DURATION',
		'premiumToCreateMarketOffer' => 'GAME_PREMIUM_TO_CREATE_MARKET_OFFER',
		'checkExpiredMarketOffersEachMinutes' => 'GAME_CHECK_EXPIRED_MARKET_OFFERS_EACH_MINUTES',
		'maxMarketOffersAtATimePerPlayer' => 'GAME_MAX_MARKET_OFFERS_AT_A_TIME_PER_PLAYER',
		'mysqlHost' => 'MYSQL_HOST',
		'mysqlUser' => 'MYSQL_USER',
		'mysqlPass' => 'MYSQL_PASSWORD',
		'mysqlDatabase' => 'MYSQL_DATABASE',
		'mysqlPort' => 'MYSQL_PORT',
		'passwordType' => 'GAME_PASSWORD_TYPE',
		'mysqlSock' => 'GAME_MYSQL_SOCKET',
		'allowChangeOutfit' => 'GAME_ALLOW_CHANGE_OUTFIT',
		'freePremium' => 'GAME_FREE_PREMIUM',
		'kickIdlePlayerAfterMinutes' => 'GAME_KICK_IDLE_PLAYER_AFTER_MINUTES',
		'maxMessageBuffer' => 'GAME_MAX_MESSAGE_BUFFER',
		'emoteSpells' => 'GAME_EMOTE_SPELLS',
		'classicEquipmentSlots' => 'GAME_CLASSIC_EQUIPMENT_SLOTS',
		'freeBlessMaxLevel' => 'GAME_FREE_BLESS_LEVEL',
		'buyHouseLevel' => 'GAME_LEVEL_TO_BUY_HOUSE',
		'rateExp' => 'GAME_RATE_EXP',
		'rateRookExp' => 'GAME_RATE_ROOK_EXP',
		'rateSkill' => 'GAME_RATE_SKILL',
		'rateLoot' => 'GAME_RATE_LOOT',
		'rateMagic' => 'GAME_RATE_MAGIC',
		'rateSpawn' => 'GAME_RATE_SPAWN',
		'deSpawnRange' => 'GAME_DE_SPAWN_RANGE',
		'deSpawnRadius' => 'GAME_DE_SPAWN_RADIUS',
		'staminaSystem' => 'GAME_STAMINA_SYSTEM',
		'warnUnsafeScripts' => 'GAME_WARN_UNSAFE_SCRIPTS',
		'convertUnsafeScripts' => 'GAME_CONVERT_UNSAFE_SCRIPTS',
		'defaultPriority' => 'GAME_DEFAULT_PRIORITY',
		'startupDatabaseOptimization' => 'GAME_STARTUP_DATABASE_OPTIMIZATION',
		'ownerName' => 'GAME_OWNER_NAME',
		'ownerEmail' => 'GAME_OWNER_EMAIL',
		'url' => 'GAME_URL',
		'location' => 'GAME_LOCATION'
	);

	public function __construct($path = false)
	{
		if($path)
			$this->loadFromFile($path);
	}

	public function loadFromFile($path)
	{
		if(Website::fileExists($path))
		{
			$content = Website::getFileContents($path);
			$this->loadFromString($content);
		}
		else
		{
			new Error_Critic('#C-2', 'ERROR: <b>#C-2</b> : Class::ConfigLUA - LUA config file doesn\'t exist. Path: <b>' . $path . '</b>');
		}
	}

	public function fileExists($path)
	{
		return Website::fileExists($path);
	}

	public function loadFromString($string)
	{
		$lines = explode("\n", $string);
		if(count($lines) > 0)
			foreach($lines as $ln => $line)
			{
				$tmp_exp = explode('=', $line, 2);
				if(count($tmp_exp) >= 2)
				{
					$key = trim($tmp_exp[0]);
					if(substr($key, 0, 2) != '--')
					{
						$value = trim($tmp_exp[1]);
						if(isset($this->environmentKeys[$key]))
						{
							$environmentValue = getenv($this->environmentKeys[$key]);
							if($environmentValue !== false && $environmentValue !== '')
							{
								if(is_numeric($environmentValue))
									$this->config[$key] = (float) $environmentValue;
								elseif(in_array(strtolower($environmentValue), array('true', 'false'), true))
									$this->config[$key] = strtolower($environmentValue) === 'true';
								else
									$this->config[$key] = (string) $environmentValue;
								continue;
							}
						}
						if(is_numeric($value))
							$this->config[ $key ] = (float) $value;
						elseif(in_array(substr($value, 0 , 1), array("'", '"')) && in_array(substr($value, -1 , 1), array("'", '"')))
							$this->config[ $key ] = (string) substr(substr($value, 1), 0, -1);
						elseif(in_array($value, array('true', 'false')))
							$this->config[ $key ] = ($value == 'true') ? true : false;
						else
						{
							if(strpos($value, 'os.getenv') !== false)
							{
								$luaValue = $this->parseLuaValue($value);
								if($luaValue !== null)
								{
									$this->config[$key] = $luaValue;
									continue;
								}
							}
							foreach($this->config as $tmp_key => $tmp_value) // load values definied by other keys, like: dailyFragsToBlackSkull = dailyFragsToRedSkull
								$value = str_replace($tmp_key, $tmp_value, $value);
							$ret = @eval("return $value;");
							if((string) $ret == '') // = parser error
							{
								new Error_Critic('', 'ERROR: <b>#C-1</b> : Class::ConfigLUA - Line <b>' . ($ln + 1) . '</b> of LUA config file is not valid [key: <b>' . $key . '</b>]');
							}
							$this->config[ $key ] = $ret;
						}
					}
				}
			}
	}

	private function parseLuaValue($value)
	{
	if(!preg_match('/os\\.getenv\\("([^"]+)"\\)/', $value, $environmentMatch))
		return null;

	$environmentName = $environmentMatch[1];
	$environmentValue = getenv($environmentName);

	if(strpos($value, ' == "true"') !== false)
	{
		if($environmentValue !== false && $environmentValue !== '')
			return strtolower($environmentValue) === 'true';
		return strpos($value, 'or "false"') !== false ? false : true;
	}

	$fallback = null;
	$orPosition = strrpos($value, ' or ');
	if($orPosition !== false)
		$fallback = trim(substr($value, $orPosition + 4));

	if(strpos($value, 'tonumber(') === 0)
	{
		if($environmentValue !== false && $environmentValue !== '' && is_numeric($environmentValue))
			return (float) $environmentValue;
		if($fallback !== null)
		{
			if(is_numeric($fallback))
				return (float) $fallback;
			if(preg_match('/^[0-9+\-*\/().\s]+$/', $fallback))
				return (float) eval('return ' . $fallback . ';');
		}
		return null;
	}

	if($environmentValue !== false && $environmentValue !== '')
		return (string) $environmentValue;
	if($fallback !== null)
	{
		$fallback = trim($fallback);
		if(strlen($fallback) >= 2 && $fallback[0] === '"' && substr($fallback, -1) === '"')
			return substr($fallback, 1, -1);
		if($fallback === 'true')
			return true;
		if($fallback === 'false')
			return false;
		if(is_numeric($fallback))
			return (float) $fallback;
	}

	return null;
	}

	public function getValue($key)
	{
		if(isset($this->config[ $key ]))
			return $this->config[ $key ];
		else
			new Error_Critic('#C-3', 'ERROR: <b>#C-3</b> : Class::ConfigLUA - Key <b>' . $key . '</b> doesn\'t exist.');
	}

	public function isSetKey($key)
	{
		return isset($this->config[ $key ]);
	}

	public function getConfig()
	{
		return $this->config;
	}
}