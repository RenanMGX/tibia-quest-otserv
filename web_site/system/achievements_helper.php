<?php
if(!defined('INITIALIZED'))
	exit;

if(!defined('ACHIEVEMENTS_BASE_STORAGE'))
	define('ACHIEVEMENTS_BASE_STORAGE', 300000);

function getAchievementsLuaPath()
{
	$candidates = array();
	try
	{
		if(class_exists('Website'))
		{
			$serverPath = Website::getWebsiteConfig()->getValue('serverPath');
			if(!empty($serverPath))
			{
				$candidates[] = rtrim((string)$serverPath, "/\\")
					. DIRECTORY_SEPARATOR . 'data'
					. DIRECTORY_SEPARATOR . 'lib'
					. DIRECTORY_SEPARATOR . 'miscellaneous'
					. DIRECTORY_SEPARATOR . 'achievements_lib.lua';
			}
		}
	}
	catch(Throwable $e)
	{
		// Ignore config lookup errors and try relative fallback
	}

	$candidates[] = __DIR__ . '/../../server/data/lib/miscellaneous/achievements_lib.lua';

	foreach($candidates as $path)
	{
		if(is_readable($path))
			return $path;
	}

	return null;
}

function unescapeLuaAchievementString($str)
{
	$str = str_replace(array('\\"', "\\'", '\\\\'), array('"', "'", '\\'), (string)$str);
	if(function_exists('mb_check_encoding') && !mb_check_encoding($str, 'UTF-8'))
		$str = mb_convert_encoding($str, 'UTF-8', 'ISO-8859-1');
	return html_entity_decode($str, ENT_QUOTES, 'UTF-8');
}

function loadServerAchievementsData()
{
	static $cache = null;
	if($cache !== null)
		return $cache;

	$cache = array(
		'base' => ACHIEVEMENTS_BASE_STORAGE,
		'max_id' => 0,
		'total_points' => 0,
		'achievements' => array()
	);

	$luaPath = getAchievementsLuaPath();
	if($luaPath === null)
		return $cache;

	$content = @file_get_contents($luaPath);
	if($content === false || $content === '')
		return $cache;

	if(preg_match('/ACHIEVEMENTS_BASE\s*=\s*(\d+)/', $content, $baseMatch))
		$cache['base'] = (int)$baseMatch[1];

	$lines = preg_split('/\r\n|\r|\n/', $content);
	foreach($lines as $line)
	{
		if(!preg_match('/^\s*\[(\d+)\]\s*=\s*\{(.+)\}\s*,?\s*(?:--.*)?$/', $line, $m))
			continue;

		$id = (int)$m[1];
		$body = $m[2];

		if(!preg_match('/\bname\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $body, $nameMatch))
			continue;

		$grade = 1;
		if(preg_match('/\bgrade\s*=\s*(\d+)/', $body, $gradeMatch))
			$grade = max(1, min(3, (int)$gradeMatch[1]));

		$points = 0;
		if(preg_match('/\bpoints\s*=\s*(\d+)/', $body, $pointsMatch))
			$points = max(0, (int)$pointsMatch[1]);

		$secret = false;
		if(preg_match('/\bsecret\s*=\s*(true|false)/', $body, $secretMatch))
			$secret = ($secretMatch[1] === 'true');

		$description = '';
		if(preg_match('/\bdescription\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $body, $descMatch))
			$description = unescapeLuaAchievementString($descMatch[1]);

		$cache['achievements'][$id] = array(
			'id' => $id,
			'name' => unescapeLuaAchievementString($nameMatch[1]),
			'grade' => $grade,
			'points' => $points,
			'secret' => $secret,
			'description' => $description
		);

		if($id > $cache['max_id'])
			$cache['max_id'] = $id;
		$cache['total_points'] += $points;
	}

	return $cache;
}

function getPlayerAchievementsData($player)
{
	$serverData = loadServerAchievementsData();
	$base = (int)$serverData['base'];
	$achievementsMap = $serverData['achievements'];

	$unlocked = array();
	$totalPoints = 0;
	$secretCount = 0;

	if($player && $player->isLoaded() && !empty($achievementsMap))
	{
		$storages = $player->getStorages();
		if(is_array($storages))
		{
			foreach($storages as $key => $value)
			{
				$storageKey = (int)$key;
				if($storageKey <= $base || (int)$value <= 0)
					continue;

				$achId = $storageKey - $base;
				if(!isset($achievementsMap[$achId]))
					continue;

				$ach = $achievementsMap[$achId];
				$unlocked[] = $ach;
				$totalPoints += (int)$ach['points'];
				if(!empty($ach['secret']))
					$secretCount++;
			}
		}
	}

	usort($unlocked, function($a, $b) {
		if($a['grade'] !== $b['grade'])
			return ($b['grade'] <=> $a['grade']);
		return strcasecmp($a['name'], $b['name']);
	});

	return array(
		'total_available' => count($achievementsMap),
		'total_points_available' => (int)$serverData['total_points'],
		'unlocked_count' => count($unlocked),
		'total_points' => $totalPoints,
		'secret_count' => $secretCount,
		'items' => $unlocked
	);
}
