<?php
if(!defined('INITIALIZED'))
	exit;

if(!defined('PSTRG_MOUNTS_CURRENTMOUNT'))
	define('PSTRG_MOUNTS_CURRENTMOUNT', 10002011);

function getOutfitBaseUrl($animated = false)
{
	return 'https://outfit-images.ots.me/1285_walk_animation/' . ($animated ? 'animoutfit.php' : 'outfit.php');
}

function loadServerMountsMap()
{
	static $mountsMap = null;
	if($mountsMap !== null)
		return $mountsMap;

	$mountsMap = array();
	try
	{
		$serverPath = Website::getWebsiteConfig()->getValue('serverPath');
		$xmlPath = rtrim((string)$serverPath, "/\\") . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'XML' . DIRECTORY_SEPARATOR . 'mounts.xml';
		if(is_readable($xmlPath))
		{
			$xml = @simplexml_load_file($xmlPath);
			if($xml && isset($xml->mount))
			{
				foreach($xml->mount as $m)
				{
					$id = (int)$m['id'];
					$clientId = (int)$m['clientid'];
					$name = trim((string)$m['name']);
					if($id > 0 && $clientId > 0)
					{
						$mountsMap[$id] = array(
							'id' => $id,
							'clientid' => $clientId,
							'name' => $name
						);
					}
				}
			}
		}
	}
	catch(Throwable $e)
	{
		// Fallback to empty map if XML cannot be read
	}
	return $mountsMap;
}

function loadServerOutfitsMap()
{
	static $outfitsMap = null;
	if($outfitsMap !== null)
		return $outfitsMap;

	$outfitsMap = array();
	try
	{
		$serverPath = Website::getWebsiteConfig()->getValue('serverPath');
		$xmlPath = rtrim((string)$serverPath, "/\\") . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'XML' . DIRECTORY_SEPARATOR . 'outfits.xml';
		if(is_readable($xmlPath))
		{
			$xml = @simplexml_load_file($xmlPath);
			if($xml && isset($xml->outfit))
			{
				foreach($xml->outfit as $o)
				{
					$lookType = (int)$o['looktype'];
					$name = trim((string)$o['name']);
					if($lookType > 0 && $name !== '')
						$outfitsMap[$lookType] = $name;
				}
			}
		}
	}
	catch(Throwable $e)
	{
		// Fallback to empty map
	}
	return $outfitsMap;
}

function getPlayerEquippedMount($SQL, $playerId)
{
	$empty = array('id' => 0, 'clientid' => 0, 'name' => '');
	$playerId = (int)$playerId;
	if($playerId <= 0)
		return $empty;

	try
	{
		$row = $SQL->query('SELECT `value` FROM `player_storage` WHERE `player_id` = ' . $playerId . ' AND `key` = ' . PSTRG_MOUNTS_CURRENTMOUNT . ' LIMIT 1')->fetch(PDO::FETCH_ASSOC);
		if($row && (int)$row['value'] > 0)
		{
			$mountId = (int)$row['value'];
			$mountsMap = loadServerMountsMap();
			if(isset($mountsMap[$mountId]))
				return $mountsMap[$mountId];
			return array('id' => $mountId, 'clientid' => 0, 'name' => 'Mount #' . $mountId);
		}
	}
	catch(Throwable $e)
	{
		// Ignore storage lookup errors
	}
	return $empty;
}

function getOutfitAddonsLabel($addons)
{
	$addons = (int)$addons;
	if($addons === 3)
		return 'Full Addons (1 & 2)';
	if($addons === 1)
		return 'Addon 1';
	if($addons === 2)
		return 'Addon 2';
	return 'None';
}

function buildOutfitImageUrl($lookType, $addons, $head, $body, $legs, $feet, $mountClientId = 0, $direction = 3, $animated = false)
{
	$lookType = max(1, (int)$lookType);
	$addons = max(0, min(3, (int)$addons));
	$head = max(0, min(132, (int)$head));
	$body = max(0, min(132, (int)$body));
	$legs = max(0, min(132, (int)$legs));
	$feet = max(0, min(132, (int)$feet));
	$mountClientId = max(0, (int)$mountClientId);
	$direction = in_array((int)$direction, array(1, 2, 3, 4), true) ? (int)$direction : 3;

	$cacheKey = substr(hash('sha256', implode('-', array($lookType, $addons, $head, $body, $legs, $feet, $mountClientId, $direction, $animated ? 1 : 0))), 0, 12);

	return getOutfitBaseUrl($animated) .
		'?id=' . $lookType .
		'&addons=' . $addons .
		'&head=' . $head .
		'&body=' . $body .
		'&legs=' . $legs .
		'&feet=' . $feet .
		'&mount=' . $mountClientId .
		'&direction=' . $direction .
		'&cache=' . $cacheKey;
}
