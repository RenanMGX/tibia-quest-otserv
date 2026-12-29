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

if(!function_exists('ha_item_img_url'))
{
	function ha_item_img_url($itemId, $base = './images/items/', $ext = '.gif')
	{
		if(function_exists('ot_item_img_url'))
			return ot_item_img_url($itemId, $base, $ext);
		$id = (int)$itemId;
		$baseStr = ($base !== null && $base !== '') ? (string)$base : './images/items/';
		$extStr = ($ext !== null && $ext !== '') ? (string)$ext : '.gif';
		$fsPath = __DIR__ . '/../images/items/' . $id . $extStr;
		$ver = @is_file($fsPath) ? (int)@filemtime($fsPath) : 0;
		$url = $baseStr . $id . $extStr;
		return $ver > 0 ? ($url . '?v=' . $ver) : $url;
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
							'tiers' => array(),
							'classes' => array(),
							'tierClasses' => array(),
							'entries' => array(),
							'entriesByTier' => array()
						);
						$inTiersBlock = false;
						$currentSubTier = null;
						continue;
					}
					if($currentItemId !== null && $currentVocId === null && $currentSubTier === null && !$inTiersBlock && preg_match('/^\t\ttier\s*=\s*(\d+)/', $line, $mTier))
					{
						$items[$currentItemId]['tier'] = (int)$mTier[1];
						continue;
					}
					if($currentItemId !== null && $currentSubTier === null && preg_match('/^\t\ttiers\s*=\s*\{/', $line))
					{
						$inTiersBlock = true;
						continue;
					}
					if($currentItemId !== null && $inTiersBlock && $currentSubTier === null && $currentVocId === null && preg_match('/^\t\t\[([1-3])\]\s*=\s*\{/', $line, $mSub))
					{
						$currentSubTier = (int)$mSub[1];
						if(!in_array($currentSubTier, $items[$currentItemId]['tiers'], true))
							$items[$currentItemId]['tiers'][] = $currentSubTier;
						if(!isset($items[$currentItemId]['tierClasses'][$currentSubTier]))
							$items[$currentItemId]['tierClasses'][$currentSubTier] = array();
						if(!isset($items[$currentItemId]['entriesByTier'][$currentSubTier]))
							$items[$currentItemId]['entriesByTier'][$currentSubTier] = array();
						continue;
					}
					if($currentItemId !== null && $inTiersBlock && $currentSubTier !== null && $currentVocId === null && preg_match('/^\t\t\t\[(1[1-9]|2[23])\]\s*=\s*\{(.*)$/', $line, $mMtVoc))
					{
						$vocId = (int)$mMtVoc[1];
						$rest = $mMtVoc[2];
						if(!in_array($vocId, $items[$currentItemId]['classes'], true))
							$items[$currentItemId]['classes'][] = $vocId;
						if(!in_array($vocId, $items[$currentItemId]['tierClasses'][$currentSubTier], true))
							$items[$currentItemId]['tierClasses'][$currentSubTier][] = $vocId;
						if($includeEntries && !isset($items[$currentItemId]['entriesByTier'][$currentSubTier][$vocId]))
						{
							$items[$currentItemId]['entriesByTier'][$currentSubTier][$vocId] = array(
								'power' => '',
								'desc' => ''
							);
						}
						if($includeEntries && preg_match('/power\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $rest, $mp1))
						{
							$pv = stripcslashes($mp1[1]);
							$items[$currentItemId]['entries'][$vocId]['power'] = $pv;
							$items[$currentItemId]['entriesByTier'][$currentSubTier][$vocId]['power'] = $pv;
						}
						if($includeEntries && preg_match('/desc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $rest, $md1))
						{
							$dv = stripcslashes($md1[1]);
							$items[$currentItemId]['entries'][$vocId]['desc'] = $dv;
							$items[$currentItemId]['entriesByTier'][$currentSubTier][$vocId]['desc'] = $dv;
						}
						if(substr_count($line, '{') > substr_count($line, '}'))
							$currentVocId = $vocId;
						continue;
					}
					if($currentItemId !== null && !$inTiersBlock && preg_match('/^\t\t\[(1[1-9]|2[23])\]\s*=\s*\{(.*)$/', $line, $mVoc))
					{
						$vocId = (int)$mVoc[1];
						$rest = $mVoc[2];
						$sTier = $items[$currentItemId]['tier'];
						if(!in_array($sTier, $items[$currentItemId]['tiers'], true))
							$items[$currentItemId]['tiers'][] = $sTier;
						if(!in_array($vocId, $items[$currentItemId]['classes'], true))
							$items[$currentItemId]['classes'][] = $vocId;
						if(!isset($items[$currentItemId]['tierClasses'][$sTier]))
							$items[$currentItemId]['tierClasses'][$sTier] = array();
						if(!in_array($vocId, $items[$currentItemId]['tierClasses'][$sTier], true))
							$items[$currentItemId]['tierClasses'][$sTier][] = $vocId;
						if($includeEntries && !isset($items[$currentItemId]['entries'][$vocId]))
						{
							$items[$currentItemId]['entries'][$vocId] = array(
								'power' => '',
								'desc' => ''
							);
						}
						if($includeEntries && !isset($items[$currentItemId]['entriesByTier'][$sTier][$vocId]))
						{
							$items[$currentItemId]['entriesByTier'][$sTier][$vocId] = array(
								'power' => '',
								'desc' => ''
							);
						}
						if($includeEntries && preg_match('/power\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $rest, $mp2))
						{
							$pv = stripcslashes($mp2[1]);
							$items[$currentItemId]['entries'][$vocId]['power'] = $pv;
							$items[$currentItemId]['entriesByTier'][$sTier][$vocId]['power'] = $pv;
						}
						if($includeEntries && preg_match('/desc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $rest, $md2))
						{
							$dv = stripcslashes($md2[1]);
							$items[$currentItemId]['entries'][$vocId]['desc'] = $dv;
							$items[$currentItemId]['entriesByTier'][$sTier][$vocId]['desc'] = $dv;
						}
						if(substr_count($line, '{') > substr_count($line, '}'))
							$currentVocId = $vocId;
						continue;
					}
					if($currentItemId !== null && $currentVocId !== null)
					{
						$powerPat = $inTiersBlock
							? '/^\t\t\t\tpower\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/'
							: '/^\t\t\tpower\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/';
						$descPat = $inTiersBlock
							? '/^\t\t\t\tdesc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/'
							: '/^\t\t\tdesc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/';
						$targetTier = $inTiersBlock ? $currentSubTier : $items[$currentItemId]['tier'];
						if($includeEntries && preg_match($powerPat, $line, $mPower))
						{
							$val = stripcslashes($mPower[1]);
							$items[$currentItemId]['entries'][$currentVocId]['power'] = $val;
							$items[$currentItemId]['entriesByTier'][$targetTier][$currentVocId]['power'] = $val;
							continue;
						}
						if($includeEntries && preg_match($descPat, $line, $mDesc))
						{
							$val = stripcslashes($mDesc[1]);
							$items[$currentItemId]['entries'][$currentVocId]['desc'] = $val;
							$items[$currentItemId]['entriesByTier'][$targetTier][$currentVocId]['desc'] = $val;
							continue;
						}
						$vocClosePat = $inTiersBlock ? '/^\t\t\t\}\s*,?\s*$/' : '/^\t\t\}\s*,?\s*$/';
						if(preg_match($vocClosePat, $line))
						{
							$currentVocId = null;
							continue;
						}
					}
					if($currentItemId !== null && $inTiersBlock && $currentVocId === null && $currentSubTier !== null && preg_match('/^\t\t\}\s*,?\s*$/', $line))
					{
						$currentSubTier = null;
						continue;
					}
					if($currentItemId !== null && $inTiersBlock && $currentVocId === null && $currentSubTier === null && preg_match('/^\t\t\}\s*,?\s*$/', $line))
					{
						$inTiersBlock = false;
						continue;
					}
					if(preg_match('/^\t\}\s*,?\s*$/', $line))
					{
						if($currentItemId !== null && !empty($items[$currentItemId]['tiers']))
						{
							sort($items[$currentItemId]['tiers'], SORT_NUMERIC);
							$items[$currentItemId]['tier'] = (int)end($items[$currentItemId]['tiers']);
						}
						$currentItemId = null;
						$currentVocId = null;
						$currentSubTier = null;
						$inTiersBlock = false;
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
		$tiers = !empty($entry['tiers']) ? $entry['tiers'] : array(isset($entry['tier']) ? (int)$entry['tier'] : 1);
		sort($tiers, SORT_NUMERIC);

		$t2Active = ($level >= 550 && (int)$t2StorageVal === 1);
		$t3Active = ($t2Active && $level >= 700 && (int)$t3StorageVal === 1);

		$bestTier = 0;
		foreach($tiers as $t)
		{
			$t = (int)$t;
			if($t < 1 || $t > 3)
				continue;
			$tierClasses = isset($entry['tierClasses'][$t]) ? $entry['tierClasses'][$t] : $entry['classes'];
			if(!$isTheOthers && !in_array($vocId, $tierClasses, true))
				continue;
			$unlocked = ($t === 1) || ($t === 2 && $t2Active) || ($t === 3 && $t3Active) || $isTheOthers;
			if($unlocked && $t > $bestTier)
				$bestTier = $t;
		}
		return $bestTier;
	}
}
