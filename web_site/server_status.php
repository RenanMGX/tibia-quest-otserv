<?php
error_reporting(E_ALL ^ E_STRICT ^ E_NOTICE);
define('DEBUG_DATABASE', false);
define('INITIALIZED', true);
define('ONLY_PAGE', false);

include_once('./system/load.loadCheck.php');
include_once('./system/load.init.php');
include_once('./system/load.database.php');
include_once('./system/load.compat.php');

header('Content-Type: application/json; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');

$isOnline = isset($config['status']['serverStatus_online']) && (int)$config['status']['serverStatus_online'] === 1;
$players = isset($config['status']['serverStatus_players']) ? (int)$config['status']['serverStatus_players'] : 0;

echo json_encode(array(
	'online' => $isOnline,
	'players' => $players,
));
