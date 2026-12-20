<?php
if(!defined('INITIALIZED'))
	exit;

// DEFINE VARIABLES FOR SCRIPTS AND LAYOUTS (no more notices 'undefinied variable'!)
if(!isset($_REQUEST['subtopic']) || empty($_REQUEST['subtopic']) || is_array($_REQUEST['subtopic']))
{
	$_REQUEST['subtopic'] = "latestnews";
}
else
	$_REQUEST['subtopic'] = (string) $_REQUEST['subtopic'];

if($_REQUEST['subtopic'] === 'forge')
	$_REQUEST['subtopic'] = 'latestnews';

if(Functions::isValidFolderName($_REQUEST['subtopic']))
{
	if(Website::fileExists("pages/" . $_REQUEST['subtopic'] . ".php"))
	{
		$subtopic = $_REQUEST['subtopic'];
	}
	else
		new Error_Critic('CRITICAL ERROR', 'Cannot load page <b>' . htmlspecialchars($_REQUEST['subtopic']) . '</b>, file does not exist.');
}
else
	new Error_Critic('CRITICAL ERROR', 'Cannot load page <b>' . htmlspecialchars($_REQUEST['subtopic']) . '</b>, invalid file name [contains illegal characters].');

// action that page should execute
if(isset($_REQUEST['action']))
	$action = (string) $_REQUEST['action'];
else
	$action = '';

$logged = false;
$account_logged = new Account();
$group_id_of_acc_logged = 0;
// with ONLY_PAGE option we want disable useless SQL queries
if(!ONLY_PAGE)
{
	if(class_exists('AdminPanel'))
		AdminPanel::ensureRoleAlignment();

	// logged boolean value: true/false
	$logged = Visitor::isLogged();
	// Account object with account of logged player or empty Account
	$account_logged = Visitor::getAccount();
	// group of acc. logged
	if(Visitor::isLogged())
		$group_id_of_acc_logged = Visitor::getAccount()->getPageAccess();

	$protected_subtopics = array(
		'accountmanagement',
		'adminpanel',
		'admin_panel',
		'buychar',
		'buypoints',
		'confirmacao',
		'donate',
		'helpdesk',
		'paypal',
		'mercadopago',
		'sellchar',
		'shopguild',
		'shopsystem',
		'store',
		'storeaddons',
		'storedeposito',
		'storemounts',
		'storepaypal'
	);

	if(!$logged && in_array($subtopic, $protected_subtopics, true) && $subtopic !== 'accountmanagement')
	{
		header('Location: index.php?subtopic=accountmanagement&expired=1');
		exit;
	}
}
$layout_name = './layouts/' . Website::getWebsiteConfig()->getValue('layout');

$title = ucwords($subtopic) . ' - ' . Website::getServerConfig()->getValue('serverName');

$topic = $subtopic;

$passwordency = Website::getServerConfig()->getValue('passwordType');
if($passwordency == 'plain')
	$passwordency = '';

$news_content = '';
$vocation_name = array();
foreach(Website::getVocations() as $vocation)
{
	$vocation_name[$vocation->getId()] = $vocation->getName();
}

$layout_ini = parse_ini_file($layout_name.'/layout_config.ini');
foreach($layout_ini as $key => $value)
	$config['site'][$key] = $value;

//###################### FUNCTIONS ######################
function microtime_float()
{
	return microtime(true);
}

function isPremium($premdays, $lastday)
{
	return Functions::isPremium($premdays, $lastday);
}

function saveconfig_ini($config)
{
	new Error_Critic('', 'function <i>saveconfig_ini</i> is deprecated. Do not use it.');
}

function password_ency($password, $account = null)
{
	new Error_Critic('', 'function <i>password_ency</i> is deprecated. Do not use it.');
}

function check_name($name)
{
	$name = trim((string) $name);
	$temp = strspn("$name", "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM0123456789- _. '");
	if($temp != strlen($name))
		return false;
	if(strlen($name) < 1)
		return false;
	if(strlen($name) > 25)
		return false;

	return true;
}

function check_account_name($name)
{
	$name = (string) $name;
	$temp = strspn("$name", "QWERTYUIOPASDFGHJKLZXCVBNM0123456789");
	if ($temp != strlen($name))
		return false;
	if(strlen($name) < 1)
		return false;
	if(strlen($name) > 32)
		return false;

	return true;
}

function check_name_new_char($name)
{
	$name = (string) $name;
	$name_to_check = strtolower($name);
	//first word can't be:
	$first_words_blocked = array('gm ', 'cm ', 'god ', 'admin ', 'administrator ', 'administrador ', 'gamemaster ', 'game master ', 'game-master ', 'tutor ', "'", '-');
	//names blocked:
	$names_blocked = array('gm', 'cm', 'god', 'admin', 'administrator', 'administrador', 'gamemaster', 'tutor');
	//name can't contain:
	$words_blocked = array(
		'gamemaster', 'game master', 'game-master', "game'master", 'administrator', 'administrador',
		'--', "''", "' ", " '", '- ', ' -', "-'", "'-", 'fuck', 'sux', 'suck', 'noob', 'tutor',
		'admin', 'god', 'porra', 'caralho', 'caralh', 'foda', 'fdp', 'puta', 'putinha', 'vadia',
		'buceta', 'bosta', 'merda', 'viado', 'viad', 'otario', 'otaria', 'retardado', 'retardada',
		'arrombado', 'arrombada', 'desgraca', 'desgraça', 'filho da puta', 'filha da puta', 'cu',
		'corno', 'corna', 'babaca', 'idiota', 'imbecil', 'pau'
	);
	foreach($first_words_blocked as $word)
		if($word == substr($name_to_check, 0, strlen($word)))
			return false;
	if(substr($name_to_check, -1) == "'" || substr($name_to_check, -1) == "-")
		return false;
	if(substr($name_to_check, 1, 1) == ' ')
		return false;
	if(substr($name_to_check, -2, 1) == " ")
		return false;
	foreach($names_blocked as $word)
		if($word == $name_to_check)
			return false;
	for($i = 0; $i < strlen($name_to_check); $i++)
		if($name_to_check[$i-1] == ' ' && $name_to_check[$i+1] == ' ')
			return false;
	foreach($words_blocked as $word)
		if (!(strpos($name_to_check, $word) === false))
			return false;
	for($i = 0; $i < strlen($name_to_check); $i++)
		if($name_to_check[$i] == $name_to_check[($i+1)] && $name_to_check[$i] == $name_to_check[($i+2)])
			return false;
	for($i = 0; $i < strlen($name_to_check); $i++)
		if($name_to_check[$i-1] == ' ' && $name_to_check[$i+1] == ' ')
			return false;
	$temp = strspn("$name", "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM0123456789- _. '");
	if ($temp != strlen($name))
		return false;
	if(strlen($name) < 1)
		return false;
	if(strlen($name) > 25)
		return false;

	return true;
}

function check_rank_name($name)
{
	$name = (string) $name;
	$temp = strspn("$name", "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM0123456789-[ ] ");
	if($temp != strlen($name))
		return false;
	if(strlen($name) < 1)
		return false;
	if(strlen($name) > 60)
		return false;

	return true;
}

function check_guild_name($name)
{
	$name = (string) $name;
	$words_blocked = array('--', "''","' ", " '", '- ', ' -', "-'", "'-", '  ');
	$temp = strspn("$name", "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM0123456789-' ");
	if($temp != strlen($name))
		return false;
	if(strlen($name) < 1)
		return false;
	if(strlen($name) > 60)
		return false;

	foreach($words_blocked as $word)
		if (!(strpos($name, $word) === false))
			return false;

	return true;
}

function check_password($pass)
{
	$pass = (string) $pass;
	if(strlen($pass) < 6 || strlen($pass) > 40)
		return false;
	if(preg_match('/[\x00-\x20\x7F]/', $pass))
		return false;
	if(!preg_match('/^[\x21-\x7E]+$/', $pass))
		return false;

	return true;
}

function check_mail($email)
{
	$email = (string) $email;
	$ok = "/[a-zA-Z0-9._-]+@[a-zA-Z0-9-]+\.[a-zA-Z]{2,4}/";
	return (preg_match($ok, $email))? true: false;
}

function items_on_player($characterid, $pid)
{
	new Error_Critic('', 'function <i>items_on_player</i> is deprecated. Do not use it. It used too many queries!');
}

function getReason($reasonId)
{
	return Functions::getBanReasonName($reasonId);
}

//################### DISPLAY FUNCTIONS #####################
//return shorter text (news ticker)
function short_text($text, $chars_limit) 
{
	if(strlen($text) > $chars_limit)
		return substr($text, 0, strrpos(substr($text, 0, $chars_limit), " ")).'...';
	else
		return $text;
}
//return text to news msg
function news_place()
{
	return '';
}
//set monster of week
function logo_monster()
{
	new Error_Critic('', 'function <i>logo_monster</i> is deprecated. Do not use it!');
}

//################### ONLINE PLAYERS HELPERS #####################
if(!function_exists('otserver_get_sample_account_name'))
{
	function otserver_get_sample_account_name()
	{
		$sampleAccountName = getenv('SAMPLE_ACCOUNT_NAME');
		if($sampleAccountName === false || $sampleAccountName === '')
			return 'otserver_templates';
		return (string) $sampleAccountName;
	}
}

if(!function_exists('otserver_can_view_sample_players'))
{
	function otserver_can_view_sample_players($SQL, $logged, $account_logged)
	{
		static $cached = null;
		if($cached !== null)
			return $cached;

		$cached = false;
		if(!$logged || !$SQL || !$account_logged)
			return $cached;

		try
		{
			$viewer = $SQL->query('SELECT type, page_access FROM accounts WHERE id=' . (int) $account_logged->getId() . ' LIMIT 1')->fetch();
			if($viewer && ((int) $viewer['type'] >= 4 || (int) $viewer['page_access'] >= 100))
				$cached = true;
		}
		catch(Exception $e)
		{
			$cached = false;
		}
		return $cached;
	}
}

if(!function_exists('otserver_fetch_online_players'))
{
	function otserver_fetch_online_players($SQL, $orderby = 'name', $includeSamples = false)
	{
		if(!$SQL)
			return array();

		$allowedOrder = array('name', 'level', 'vocation');
		if(!in_array($orderby, $allowedOrder, true))
			$orderby = 'name';

		$whereSample = '';
		if(!$includeSamples)
		{
			$sampleLower = strtolower(otserver_get_sample_account_name());
			$whereSample = ' AND LOWER(' . $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ') NOT LIKE \'%sample%\''
				. ' AND LOWER(' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('name') . ') != ' . $SQL->quote($sampleLower);
		}

		$sql = 'SELECT '
			. $SQL->tableName('accounts') . '.' . $SQL->fieldName('flag') . ', '
			. $SQL->tableName('accounts') . '.' . $SQL->fieldName('name') . ' AS account_name, '
			. $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ', '
			. $SQL->tableName('players') . '.' . $SQL->fieldName('vocation') . ', '
			. $SQL->tableName('players') . '.' . $SQL->fieldName('level') . ', '
			. $SQL->tableName('players') . '.' . $SQL->fieldName('skull')
			. ' FROM ' . $SQL->tableName('accounts')
			. ' INNER JOIN ' . $SQL->tableName('players')
			. ' ON ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players') . '.' . $SQL->fieldName('account_id')
			. ' INNER JOIN ' . $SQL->tableName('players_online')
			. ' ON ' . $SQL->tableName('players') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players_online') . '.' . $SQL->fieldName('player_id')
			. ' WHERE 1=1' . $whereSample
			. ' ORDER BY ' . $SQL->tableName('players') . '.' . $SQL->fieldName($orderby);

		return $SQL->query($sql)->fetchAll();
	}
}

if(!function_exists('otserver_count_online_players'))
{
	function otserver_count_online_players($SQL, $includeSamples = false)
	{
		if(!$SQL)
			return null;

		$whereSample = '';
		if(!$includeSamples)
		{
			$sampleLower = strtolower(otserver_get_sample_account_name());
			$whereSample = ' AND LOWER(' . $SQL->tableName('players') . '.' . $SQL->fieldName('name') . ') NOT LIKE \'%sample%\''
				. ' AND LOWER(' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('name') . ') != ' . $SQL->quote($sampleLower);
		}

		try
		{
			$sql = 'SELECT COUNT(*) AS total'
				. ' FROM ' . $SQL->tableName('players_online')
				. ' INNER JOIN ' . $SQL->tableName('players')
				. ' ON ' . $SQL->tableName('players') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players_online') . '.' . $SQL->fieldName('player_id')
				. ' INNER JOIN ' . $SQL->tableName('accounts')
				. ' ON ' . $SQL->tableName('accounts') . '.' . $SQL->fieldName('id') . ' = ' . $SQL->tableName('players') . '.' . $SQL->fieldName('account_id')
				. ' WHERE 1=1' . $whereSample;
			$row = $SQL->query($sql)->fetch();
			return $row ? (int) $row['total'] : 0;
		}
		catch(Exception $e)
		{
			return null;
		}
	}
}

// we don't want to count AJAX scripts/guild images as page views, we also don't need status
if(!ONLY_PAGE)
{
	// STATUS CHECKER
	$statustimeout = 1;
	foreach(explode("*", str_replace(" ", "", $config['server']['statusTimeout'])) as $status_var)
		if($status_var > 0)
			$statustimeout = $statustimeout * $status_var;
	$statustimeout = $statustimeout / 1000;
	if($statustimeout <= 0)
		$statustimeout = 5;
	$checkInterval = max(8, (int) ceil($statustimeout) + 3);

	$runtimeCacheDir = rtrim(sys_get_temp_dir(), "/\\");
	$statusCachePath = $runtimeCacheDir . DIRECTORY_SEPARATOR . 'otserver_serverstatus.ini';
	$statusLockPath = $runtimeCacheDir . DIRECTORY_SEPARATOR . 'otserver_serverstatus.lock';

	$readStatusCache = function($path) use ($checkInterval) {
		$defaults = array(
			'serverStatus_checkInterval' => $checkInterval,
			'serverStatus_lastCheck' => 0,
			'serverStatus_lastOnline' => 0,
			'serverStatus_online' => 0,
			'serverStatus_players' => 0,
			'serverStatus_playersMax' => 0,
			'serverStatus_uptime' => '0h 0m',
			'serverStatus_monsters' => 0
		);
		if(!file_exists($path))
			return $defaults;
		$parsed = @parse_ini_file($path);
		if(!is_array($parsed))
			return $defaults;
		return array_merge($defaults, $parsed);
	};

	$config['status'] = $readStatusCache($statusCachePath);
	$now = time();
	$lastCheck = isset($config['status']['serverStatus_lastCheck']) ? (int) $config['status']['serverStatus_lastCheck'] : 0;
	if($lastCheck > $now || $lastCheck + $checkInterval <= $now)
	{
		$lockHandle = @fopen($statusLockPath, 'c+');
		if($lockHandle)
			@flock($lockHandle, LOCK_EX);

		$config['status'] = $readStatusCache($statusCachePath);
		$now = time();
		$lastCheck = isset($config['status']['serverStatus_lastCheck']) ? (int) $config['status']['serverStatus_lastCheck'] : 0;
		if($lastCheck > $now || $lastCheck + $checkInterval <= $now)
		{
			$previousOnline = isset($config['status']['serverStatus_online']) ? (int) $config['status']['serverStatus_online'] : 0;
			$lastOnline = isset($config['status']['serverStatus_lastOnline']) ? (int) $config['status']['serverStatus_lastOnline'] : 0;
			$statusHost = getenv('GAME_STATUS_HOST');
			if($statusHost === false || trim($statusHost) === '')
				$statusHost = $config['server']['publicHost'];
			$statusInfo = new ServerStatus($statusHost, $config['server']['statusProtocolPort'], 2);
			$isOnline = $statusInfo->isOnline();
			$now = time();

			if($isOnline)
			{
				$config['status']['serverStatus_online'] = 1;
				$config['status']['serverStatus_lastOnline'] = $now;
				$config['status']['serverStatus_players'] = (int) $statusInfo->getPlayersCount();
				$config['status']['serverStatus_playersMax'] = (int) $statusInfo->getPlayersMaxCount();
				$h = floor($statusInfo->getUptime() / 3600);
				$m = floor(($statusInfo->getUptime() - $h*3600) / 60);
				$config['status']['serverStatus_uptime'] = $h.'h '.$m.'m';
				$config['status']['serverStatus_monsters'] = (int) $statusInfo->getMonsters();
			}
			elseif(!($statusInfo->wasConnected() && $previousOnline === 1 && $lastOnline > 0 && ($now - $lastOnline) < 60))
			{
				$config['status']['serverStatus_online'] = 0;
				$config['status']['serverStatus_players'] = 0;
				$config['status']['serverStatus_playersMax'] = 0;
			}

			$config['status']['serverStatus_checkInterval'] = $checkInterval;
			$config['status']['serverStatus_lastCheck'] = $now;

			$file_data = '';
			foreach($config['status'] as $param => $data)
				$file_data .= $param . ' = "' . str_replace('"', '', (string) $data) . '"' . "\n";

			$tmpStatusPath = $statusCachePath . '.' . getmypid() . '.tmp';
			if(@file_put_contents($tmpStatusPath, $file_data) !== false)
				@rename($tmpStatusPath, $statusCachePath);
		}

		if($lockHandle)
		{
			@flock($lockHandle, LOCK_UN);
			@fclose($lockHandle);
		}
	}

	// Keep online player count synchronized in real time with players_online (same filter as whoisonline)
	$isServerOnlineNow = isset($config['status']['serverStatus_online']) && (int) $config['status']['serverStatus_online'] === 1;
	if($isServerOnlineNow)
	{
		$canViewSamples = otserver_can_view_sample_players($SQL, $logged, $account_logged);
		$realOnlineCount = otserver_count_online_players($SQL, $canViewSamples);
		if($realOnlineCount !== null)
			$config['status']['serverStatus_players'] = $realOnlineCount;
	}
	else
	{
		$config['status']['serverStatus_players'] = 0;
	}

	//PAGE VIEWS COUNTER
	$views_counter = "cache/DONT_EDIT_usercounter.txt";
	if(!is_writable($views_counter))
		$views_counter = $runtimeCacheDir . DIRECTORY_SEPARATOR . 'otserver_usercounter.txt';
	if (file_exists($views_counter))
	{
		$actie = @fopen($views_counter, "r+");
		if($actie)
		{
			$page_views = (int) fgets($actie, 16);
			$page_views++;
			rewind($actie);
			fputs($actie, (string) $page_views, 16);
			fclose($actie);
		}
		else
			$page_views = (int) @file_get_contents($views_counter);
	}
	else
	{
		$page_views = 1;
		$actie = @fopen($views_counter, "w");
		if($actie)
		{
			fputs($actie, (string) $page_views, 16);
			fclose($actie);
		}
	}
}