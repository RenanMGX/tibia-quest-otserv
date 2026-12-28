<?php
if(!defined('INITIALIZED'))
	exit;

if(!function_exists('ha_find_readable_path'))
{
	function ha_find_readable_path($relFromData)
	{
		$candidates = array(
			'/opt/otserver/data/' . ltrim($relFromData, '/'),
			__DIR__ . '/../../server/data/' . ltrim($relFromData, '/')
		);
		foreach($candidates as $p)
		{
			if(@is_file($p) && @is_readable($p))
				return $p;
		}
		return null;
	}
}

if(!function_exists('ha_to_utf8'))
{
	function ha_to_utf8($str)
	{
		$s = (string)$str;
		if($s === '')
			return '';
		if(function_exists('mb_check_encoding') && mb_check_encoding($s, 'UTF-8'))
			return $s;
		if(function_exists('mb_convert_encoding'))
			return mb_convert_encoding($s, 'UTF-8', 'ISO-8859-1');
		return utf8_encode($s);
	}
}

if(!function_exists('ha_load_affinity_catalog'))
{
	/**
	 * Carrega de server/data/lib/super_promotions.lua o mapa de itens com Poder Oculto,
	 * seus tiers (1/2/3), classes compatíveis e aliases.
	 */
	function ha_load_affinity_catalog($includeEntries = false)
	{
		static $cacheLight = null;
		static $cacheFull = null;
		if($includeEntries && $cacheFull !== null)
			return $cacheFull;
		if(!$includeEntries && $cacheLight !== null)
			return $cacheLight;

		$items = array();
		$aliases = array();

		$luaPath = ha_find_readable_path('lib/super_promotions.lua');
		$luaRaw = $luaPath ? @file_get_contents($luaPath) : '';
		if($luaRaw)
		{
			$luaUtf8 = ha_to_utf8($luaRaw);

			$startPos = strpos($luaUtf8, 'SuperPromotions.AFFINITY_ITEMS = {');
			$endPos = $startPos !== false ? strpos($luaUtf8, "\n}", $startPos) : false;
			if($startPos !== false)
			{
				$block = $endPos !== false
					? substr($luaUtf8, $startPos, $endPos - $startPos)
					: substr($luaUtf8, $startPos);

				$lines = preg_split('/\r\n|\r|\n/', $block);
				$currentItemId = null;
				$currentVocId = null;

				foreach($lines as $line)
				{
					if(preg_match('/^\t\[(\d+)\]\s*=\s*\{\s*(?:--\s*(.+?))?\s*$/', $line, $mItem))
					{
						$currentItemId = (int)$mItem[1];
						$currentVocId = null;
						$rawName = isset($mItem[2]) ? trim(preg_replace('/\s*\([^)]*\)\s*$/', '', $mItem[2])) : ('Item #' . $currentItemId);
						$items[$currentItemId] = array(
							'id' => $currentItemId,
							'name' => $rawName !== '' ? $rawName : ('Item #' . $currentItemId),
							'tier' => 1,
							'classes' => array(),
							'entries' => array()
						);
						continue;
					}
					if($currentItemId !== null && $currentVocId === null && preg_match('/^\t\ttier\s*=\s*(\d+)/', $line, $mTier))
					{
						$items[$currentItemId]['tier'] = (int)$mTier[1];
						continue;
					}
					if($currentItemId !== null && preg_match('/^\t\t\[(1[1-9]|2[23])\]\s*=\s*\{/', $line, $mVoc))
					{
						$vocId = (int)$mVoc[1];
						$currentVocId = $vocId;
						if(!in_array($vocId, $items[$currentItemId]['classes'], true))
							$items[$currentItemId]['classes'][] = $vocId;
						if($includeEntries && !isset($items[$currentItemId]['entries'][$vocId]))
						{
							$items[$currentItemId]['entries'][$vocId] = array(
								'power' => '',
								'desc' => ''
							);
						}
						continue;
					}
					if($currentItemId !== null && $currentVocId !== null)
					{
						if($includeEntries && preg_match('/^\t\t\tpower\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $line, $mPower))
						{
							$items[$currentItemId]['entries'][$currentVocId]['power'] = stripcslashes($mPower[1]);
							continue;
						}
						if($includeEntries && preg_match('/^\t\t\tdesc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $line, $mDesc))
						{
							$items[$currentItemId]['entries'][$currentVocId]['desc'] = stripcslashes($mDesc[1]);
							continue;
						}
						if(preg_match('/^\t\t\}\s*,?\s*$/', $line))
						{
							$currentVocId = null;
							continue;
						}
					}
					if(preg_match('/^\t\}\s*,?\s*$/', $line))
					{
						$currentItemId = null;
						$currentVocId = null;
					}
				}
			}

			$aliasStart = strpos($luaUtf8, 'SuperPromotions.AFFINITY_ALIASES = {');
			$aliasEnd = $aliasStart !== false ? strpos($luaUtf8, "\n}", $aliasStart) : false;
			if($aliasStart !== false)
			{
				$aliasBlock = $aliasEnd !== false
					? substr($luaUtf8, $aliasStart, $aliasEnd - $aliasStart)
					: substr($luaUtf8, $aliasStart);
				if(preg_match_all('/^\s*\[(\d+)\]\s*=\s*(\d+)/m', $aliasBlock, $am, PREG_SET_ORDER))
				{
					foreach($am as $row)
					{
						$aliases[(int)$row[1]] = (int)$row[2];
					}
				}
			}
		}

		$result = array('items' => $items, 'aliases' => $aliases);
		if($includeEntries)
			$cacheFull = $result;
		else
			$cacheLight = $result;
		return $result;
	}
}

if(!function_exists('ha_is_super_vocation_id'))
{
	function ha_is_super_vocation_id($vocId, $groupId = 1)
	{
		$vocId = (int)$vocId;
		$groupId = (int)$groupId;
		if(($vocId >= 11 && $vocId <= 19) || $vocId === 22 || $vocId === 23)
			return true;
		if($vocId === 24 && $groupId >= 4)
			return true;
		return false;
	}
}

if(!function_exists('ha_resolve_active_item_tier'))
{
	/**
	 * Retorna o Tier (1, 2 ou 3) efetivamente ativo para um item equipado no personagem,
	 * ou 0 caso o item não tenha poder oculto ativo para a vocação/nível/despertar do personagem.
	 */
	function ha_resolve_active_item_tier($itemId, $vocId, $groupId, $level, $t2StorageVal, $t3StorageVal)
	{
		$itemId = (int)$itemId;
		$vocId = (int)$vocId;
		$groupId = (int)$groupId;
		$level = (int)$level;

		if($itemId <= 0 || !ha_is_super_vocation_id($vocId, $groupId))
			return 0;

		$catalog = ha_load_affinity_catalog(false);
		$aliases = $catalog['aliases'];
		$items = $catalog['items'];

		$canonicalId = isset($aliases[$itemId]) ? (int)$aliases[$itemId] : $itemId;
		if(!isset($items[$canonicalId]))
			return 0;

		$entry = $items[$canonicalId];
		if(empty($entry['classes']))
			return 0;

		$isTheOthers = ($vocId === 24 && $groupId >= 4);
		if(!$isTheOthers && !in_array($vocId, $entry['classes'], true))
			return 0;

		$itemTier = isset($entry['tier']) ? (int)$entry['tier'] : 1;
		if($itemTier < 1 || $itemTier > 3)
			$itemTier = 1;

		if($isTheOthers)
			return $itemTier;

		$t2Active = ($level >= 550 && (int)$t2StorageVal === 1);
		$t3Active = ($t2Active && $level >= 700 && (int)$t3StorageVal === 1);

		if($itemTier === 1)
			return 1;
		if($itemTier === 2)
			return $t2Active ? 2 : 0;
		if($itemTier === 3)
			return $t3Active ? 3 : 0;

		return 0;
	}
}
