<?php
if(!defined('INITIALIZED'))
	exit;

require_once __DIR__ . '/../system/hidden_affinities_helper.php';

$main_content .= '';

if(!function_exists('ha_caption_box'))
{
	function ha_caption_box($title)
	{
		return '
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(./layouts/tibiacom/images/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(./layouts/tibiacom/images/content/box-frame-vertical.gif);"></span>
				<div class="Text">' . htmlspecialchars($title, ENT_QUOTES, 'UTF-8') . '</div>
				<span class="CaptionVerticalRight" style="background-image:url(./layouts/tibiacom/images/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(./layouts/tibiacom/images/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(./layouts/tibiacom/images/content/box-frame-edge.gif);"></span>
			</div>
		</div>';
	}
}

if(!function_exists('ha_format_power_desc'))
{
	function ha_format_power_desc($raw)
	{
		$parts = preg_split('/\s*\|\s*/', trim((string)$raw));
		if(!$parts || count($parts) === 0)
			return '';
		$html = '';
		foreach($parts as $seg)
		{
			$seg = trim($seg);
			if($seg === '')
				continue;
			if(preg_match('/^\[([^\]]+)\]\s*(.*)$/s', $seg, $m))
			{
				$tag = trim($m[1]);
				$body = trim($m[2]);
				$isTradeoff = (stripos($tag, 'Trade-off') !== false);
				$tagCls = 'ha-desc-tag' . ($isTradeoff ? ' is-tradeoff' : '');
				$html .= '<div class="ha-desc-line"><span class="' . $tagCls . '">[' . htmlspecialchars($tag, ENT_QUOTES, 'UTF-8') . ']</span> ' . htmlspecialchars($body, ENT_QUOTES, 'UTF-8') . '</div>';
			}
			else
			{
				$html .= '<div class="ha-desc-line">' . htmlspecialchars($seg, ENT_QUOTES, 'UTF-8') . '</div>';
			}
		}
		return $html;
	}
}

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

if(!function_exists('ha_format_duration'))
{
	function ha_format_duration($sec)
	{
		$sec = (int)$sec;
		if($sec <= 0)
			return '';
		if($sec % 3600 === 0 && $sec >= 3600)
			return ($sec / 3600) . 'h';
		if($sec >= 60)
		{
			$m = (int)floor($sec / 60);
			$s = $sec % 60;
			return $s > 0 ? ($m . 'm ' . $s . 's') : ($m . 'm');
		}
		return $sec . 's';
	}
}

if(!function_exists('ha_classify_item_category'))
{
	function ha_classify_item_category($name, $attrs)
	{
		$wt = isset($attrs['weapontype']) ? strtolower((string)$attrs['weapontype']) : '';
		$st = isset($attrs['slottype']) ? strtolower((string)$attrs['slottype']) : '';
		$lname = strtolower((string)$name);

		if($wt === 'sword') return 'swords';
		if($wt === 'axe') return 'axes';
		if($wt === 'club') return 'clubs';
		if($wt === 'fist') return 'fist';
		if($wt === 'distance' || $wt === 'ammunition') return 'distance';
		if($wt === 'wand' || strpos($lname, 'wand') !== false || strpos($lname, ' rod') !== false) return 'wands';
		if($wt === 'shield')
		{
			if(!empty($attrs['magiclevelpoints']) || strpos($lname, 'spellbook') !== false || strpos($lname, 'folio') !== false || strpos($lname, 'tome') !== false || strpos($lname, 'scroll') !== false || strpos($lname, 'grimoire') !== false)
				return 'spellbooks';
			return 'shields';
		}
		if(strpos($lname, 'quiver') !== false)
			return 'distance';
		if(strpos($lname, 'grimoire') !== false || strpos($lname, 'spellbook') !== false)
			return 'spellbooks';
		if($st === 'head') return 'helmets';
		if($st === 'body') return 'armors';
		if($st === 'legs') return 'legs';
		if($st === 'feet') return 'boots';
		if($st === 'necklace') return 'amulets';
		if($st === 'ring' || strpos($lname, "noxious spawn") !== false) return 'rings';
		if($st === 'backpack') return 'relics';
		if($st === 'ammo')
		{
			if(!empty($attrs['ammotype']) || $wt === 'ammunition')
				return 'distance';
			return 'relics';
		}
		return 'relics';
	}
}

$superClasses = array(
	11 => array('name' => 'Inferno Sorcerer',  'parent' => 'MS', 'color' => '#d9480f'),
	12 => array('name' => 'Void Sorcerer',     'parent' => 'MS', 'color' => '#6b21a8'),
	19 => array('name' => 'Tempest Sorcerer',  'parent' => 'MS', 'color' => '#0ea5e9'),
	13 => array('name' => 'Terra Druid',       'parent' => 'ED', 'color' => '#1e7e34'),
	14 => array('name' => 'Frost Druid',       'parent' => 'ED', 'color' => '#0b7285'),
	15 => array('name' => 'Holy Paladin',      'parent' => 'RP', 'color' => '#b45309'),
	16 => array('name' => 'Iron Paladin',      'parent' => 'RP', 'color' => '#6d4c41'),
	17 => array('name' => 'Blood Knight',      'parent' => 'EK', 'color' => '#a92222'),
	18 => array('name' => 'Templar Knight',    'parent' => 'EK', 'color' => '#9a6b06'),
	22 => array('name' => 'Storm Monk',        'parent' => 'EM', 'color' => '#0284c7'),
	23 => array('name' => 'Jade Monk',         'parent' => 'EM', 'color' => '#059669')
);

$categoryDefs = array(
	'swords'     => array('label' => 'Espadas (Swords)',                 'short' => 'Swords'),
	'axes'       => array('label' => 'Machados (Axes)',                  'short' => 'Axes'),
	'clubs'      => array('label' => 'Clavas (Clubs)',                   'short' => 'Clubs'),
	'fist'       => array('label' => 'Punhos & Armas de Monge (Fist)',   'short' => 'Fist / Monk'),
	'distance'   => array('label' => 'Arcos, Bestas, Aljavas & Munições','short' => 'Distance'),
	'wands'      => array('label' => 'Varinhas & Cajados (Wands & Rods)','short' => 'Wands / Rods'),
	'spellbooks' => array('label' => 'Spellbooks, Tomos & Grimórios',    'short' => 'Spellbooks'),
	'shields'    => array('label' => 'Escudos (Shields)',                'short' => 'Shields'),
	'helmets'    => array('label' => 'Elmos & Chapéus (Helmets)',        'short' => 'Helmets'),
	'armors'     => array('label' => 'Armaduras & Mantos (Armors)',      'short' => 'Armors'),
	'legs'       => array('label' => 'Calças & Grevas (Legs)',           'short' => 'Legs'),
	'boots'      => array('label' => 'Botas & Calçados (Boots)',         'short' => 'Boots'),
	'amulets'    => array('label' => 'Amuletos & Colares (Amulets)',     'short' => 'Amulets'),
	'rings'      => array('label' => 'Anéis (Rings)',                    'short' => 'Rings'),
	'relics'     => array('label' => 'Mochilas, Luz & Relíquias',        'short' => 'Mochilas / Relíquias'),
);

$rawCatalog = ha_load_affinity_catalog(true);
$affinityItems = array();
$multiTierItemsCount = 0;
$totalCatalogPairs = 0;
$tierCounts = array(1 => 0, 2 => 0, 3 => 0);
$tierPairs = array(1 => 0, 2 => 0, 3 => 0);

foreach($rawCatalog['items'] as $cid => $rawIt)
{
	$itemTiers = !empty($rawIt['tiers']) ? $rawIt['tiers'] : array(isset($rawIt['tier']) ? (int)$rawIt['tier'] : 1);
	sort($itemTiers, SORT_NUMERIC);
	if(count($itemTiers) > 1)
		$multiTierItemsCount++;

	$validClasses = array();
	$validEntries = array();
	$validTierClasses = array();
	$validEntriesByTier = array();

	foreach($itemTiers as $tNum)
	{
		$tNum = (int)$tNum;
		$tClsList = isset($rawIt['tierClasses'][$tNum]) ? $rawIt['tierClasses'][$tNum] : $rawIt['classes'];
		$validTierClasses[$tNum] = array();
		$validEntriesByTier[$tNum] = array();
		foreach($tClsList as $vocId)
		{
			if(isset($superClasses[$vocId]))
			{
				if(!in_array($vocId, $validClasses, true))
					$validClasses[] = $vocId;
				$validTierClasses[$tNum][] = $vocId;
				if(isset($rawIt['entriesByTier'][$tNum][$vocId]))
					$validEntriesByTier[$tNum][$vocId] = $rawIt['entriesByTier'][$tNum][$vocId];
				elseif(isset($rawIt['entries'][$vocId]))
					$validEntriesByTier[$tNum][$vocId] = $rawIt['entries'][$vocId];
			}
		}
	}
	foreach($validClasses as $vocId)
	{
		if(isset($rawIt['entries'][$vocId]))
			$validEntries[$vocId] = $rawIt['entries'][$vocId];
	}

	$affinityItems[$cid] = array(
		'id' => $cid,
		'name' => $rawIt['name'],
		'catKey' => 'relics',
		'tier' => (int)end($itemTiers),
		'minTier' => (int)$itemTiers[0],
		'tiers' => $itemTiers,
		'reqLevel' => 0,
		'powerScore' => 0,
		'attrs' => array(),
		'statBadges' => array(),
		'classes' => $validClasses,
		'tierClasses' => $validTierClasses,
		'entries' => $validEntries,
		'entriesByTier' => $validEntriesByTier
	);
}

// Parse real item definitions from server/data/items/items.xml, weapons.xml & movements.xml
$xmlReqLvl = array();
foreach(array('weapons/weapons.xml', 'movements/movements.xml') as $relXml)
{
	$xp = ha_find_readable_path($relXml);
	if(!$xp)
		continue;
	$rawXml = @file_get_contents($xp);
	if(!$rawXml)
		continue;
	if(preg_match_all('/<(?:melee|distance|wand|ammunition|weapon|movevent)\b([^>]+)>/i', $rawXml, $tagMatches))
	{
		foreach($tagMatches[1] as $attrStr)
		{
			if(!preg_match('/\blevel\s*=\s*"(\d+)"/i', $attrStr, $mLvl))
				continue;
			$lvl = (int)$mLvl[1];
			if(preg_match('/\b(?:item)?id\s*=\s*"(\d+)"/i', $attrStr, $mId))
			{
				$iid = (int)$mId[1];
				if(!isset($xmlReqLvl[$iid]) || $lvl > $xmlReqLvl[$iid])
					$xmlReqLvl[$iid] = $lvl;
			}
			elseif(preg_match('/\bfromid\s*=\s*"(\d+)"/i', $attrStr, $mFrom) && preg_match('/\btoid\s*=\s*"(\d+)"/i', $attrStr, $mTo))
			{
				$a = (int)$mFrom[1];
				$b = (int)$mTo[1];
				for($k = $a; $k <= $b; $k++)
				{
					if(isset($affinityItems[$k]) && (!isset($xmlReqLvl[$k]) || $lvl > $xmlReqLvl[$k]))
						$xmlReqLvl[$k] = $lvl;
				}
			}
		}
	}
}

$itemsXmlPath = ha_find_readable_path('items/items.xml');
if($itemsXmlPath && count($affinityItems) > 0)
{
	if(class_exists('XMLReader'))
	{
		$xr = new XMLReader();
		if(@$xr->open($itemsXmlPath))
		{
			while($xr->read())
			{
				if($xr->nodeType !== XMLReader::ELEMENT || $xr->name !== 'item')
					continue;
				$sid = $xr->getAttribute('id');
				if(!$sid)
					continue;
				$iid = (int)$sid;
				if(!isset($affinityItems[$iid]))
					continue;
				$xmlName = trim((string)$xr->getAttribute('name'));
				if($xmlName !== '')
					$affinityItems[$iid]['name'] = ucwords(ha_to_utf8($xmlName));
				$nodeXml = $xr->readOuterXml();
				$attrs = array();
				if($nodeXml && preg_match_all('/<attribute\s+key="([^"]+)"\s+value="([^"]*)"/i', $nodeXml, $am, PREG_SET_ORDER))
				{
					foreach($am as $row)
					{
						$attrs[strtolower($row[1])] = ha_to_utf8($row[2]);
					}
				}
				$affinityItems[$iid]['attrs'] = $attrs;
			}
			$xr->close();
		}
	}
	else
	{
		$ixRaw = @file_get_contents($itemsXmlPath);
		if($ixRaw && preg_match_all('/<item\s+[^>]*id="(\d+)"([^>]*)>(.*?)<\/item>/is', $ixRaw, $im, PREG_SET_ORDER))
		{
			foreach($im as $m)
			{
				$iid = (int)$m[1];
				if(!isset($affinityItems[$iid]))
					continue;
				if(preg_match('/\bname="([^"]+)"/i', $m[2], $nm))
					$affinityItems[$iid]['name'] = ucwords(ha_to_utf8($nm[1]));
				$attrs = array();
				if(preg_match_all('/<attribute\s+key="([^"]+)"\s+value="([^"]*)"/i', $m[3], $am, PREG_SET_ORDER))
				{
					foreach($am as $row)
						$attrs[strtolower($row[1])] = ha_to_utf8($row[2]);
				}
				$affinityItems[$iid]['attrs'] = $attrs;
			}
		}
	}
}

$elementMap = array(
	'elementfire'   => 'Fire',
	'elementice'    => 'Ice',
	'elementenergy' => 'Energy',
	'elementearth'  => 'Earth',
	'elementdeath'  => 'Death',
	'elementholy'   => 'Holy'
);
$absorbMap = array(
	'absorbpercentall'       => 'Todos',
	'absorbpercentphysical'  => 'Físico',
	'absorbpercentfire'      => 'Fogo',
	'absorbpercentice'       => 'Gelo',
	'absorbpercentenergy'    => 'Energia',
	'absorbpercentearth'     => 'Terra',
	'absorbpercentdeath'     => 'Death',
	'absorbpercentholy'      => 'Holy',
	'absorbpercentmagic'     => 'Mágico',
	'absorbpercentmanadrain' => 'Mana Drain',
	'absorbpercentlifedrain' => 'Life Drain',
	'absorbpercentdrown'     => 'Drown'
);

foreach($affinityItems as $iid => &$it)
{
	$attrs = $it['attrs'];
	$reqLvl = isset($xmlReqLvl[$iid]) ? $xmlReqLvl[$iid] : 0;
	foreach(array('level', 'minlevel', 'requiredlevel') as $lk)
	{
		if(isset($attrs[$lk]))
			$reqLvl = max($reqLvl, (int)$attrs[$lk]);
	}
	$it['reqLevel'] = $reqLvl;
	$it['catKey'] = ha_classify_item_category($it['name'], $attrs);

	$badges = array();
	$badges[] = array(
		'text' => $reqLvl > 0 ? ('Lv. ' . $reqLvl . '+') : 'Qualquer Nv.',
		'cls' => $reqLvl >= 401 ? 'is-lvl-t3' : ($reqLvl >= 300 ? 'is-lvl-t2' : 'is-lvl')
	);

	$atk = isset($attrs['attack']) ? (int)$attrs['attack'] : 0;
	$elemDmg = 0;
	$elemNotes = array();
	foreach($elementMap as $ek => $eLabel)
	{
		if(!empty($attrs[$ek]))
		{
			$ev = (int)$attrs[$ek];
			$elemDmg += $ev;
			$elemNotes[] = '+' . $ev . ' ' . $eLabel;
		}
	}
	if($atk > 0 || $elemDmg > 0)
	{
		$atkTxt = 'Atk: ' . $atk;
		if(count($elemNotes) > 0)
			$atkTxt .= ' (' . implode(', ', $elemNotes) . ')';
		$badges[] = array('text' => $atkTxt, 'cls' => 'is-off');
	}

	$arm = isset($attrs['armor']) ? (int)$attrs['armor'] : 0;
	if($arm > 0)
		$badges[] = array('text' => 'Arm: ' . $arm, 'cls' => 'is-arm');

	$def = isset($attrs['defense']) ? (int)$attrs['defense'] : 0;
	$edef = isset($attrs['extradef']) ? (int)$attrs['extradef'] : 0;
	if($def > 0 || $edef != 0)
	{
		$defTxt = 'Def: ' . $def . ($edef != 0 ? (' ' . ($edef > 0 ? '+' : '') . $edef) : '');
		$badges[] = array('text' => $defTxt, 'cls' => 'is-def');
	}

	$ml = isset($attrs['magiclevelpoints']) ? (int)$attrs['magiclevelpoints'] : 0;
	if($ml != 0)
		$badges[] = array('text' => ($ml > 0 ? '+' : '') . $ml . ' ML', 'cls' => 'is-stat');

	$skillsBonus = 0;
	foreach(array('skillsword' => 'Sword', 'skillaxe' => 'Axe', 'skillclub' => 'Club', 'skilldist' => 'Dist', 'skillfist' => 'Fist', 'skillshield' => 'Shield') as $sk => $sLbl)
	{
		if(!empty($attrs[$sk]))
		{
			$sv = (int)$attrs[$sk];
			$skillsBonus += abs($sv);
			$badges[] = array('text' => ($sv > 0 ? '+' : '') . $sv . ' ' . $sLbl, 'cls' => 'is-stat');
		}
	}

	$range = isset($attrs['range']) ? (int)$attrs['range'] : 0;
	if($range > 0)
		$badges[] = array('text' => 'Range: ' . $range, 'cls' => 'is-util');

	$hc = isset($attrs['maxhitchance']) ? (int)$attrs['maxhitchance'] : (isset($attrs['hitchance']) ? (int)$attrs['hitchance'] : 0);
	if($hc != 0)
		$badges[] = array('text' => ($hc > 0 ? '+' : '') . $hc . '% Hit', 'cls' => 'is-util');

	$critC = isset($attrs['skillcriticalchance']) ? (int)$attrs['skillcriticalchance'] : 0;
	$critD = isset($attrs['skillcriticaldamage']) ? (int)$attrs['skillcriticaldamage'] : 0;
	if($critC > 0 || $critD > 0)
		$badges[] = array('text' => sprintf('Crit +%d%% / +%d%%', $critC, $critD), 'cls' => 'is-off');

	$lifeC = isset($attrs['skilllifechance']) ? (int)$attrs['skilllifechance'] : 0;
	$lifeA = isset($attrs['skilllifeamount']) ? (int)$attrs['skilllifeamount'] : 0;
	if($lifeC > 0 && $lifeA > 0)
		$badges[] = array('text' => sprintf('Life Leech %d%%', $lifeA), 'cls' => 'is-stat');

	$manaC = isset($attrs['skillmanachance']) ? (int)$attrs['skillmanachance'] : 0;
	$manaA = isset($attrs['skillmanaamount']) ? (int)$attrs['skillmanaamount'] : 0;
	if($manaC > 0 && $manaA > 0)
		$badges[] = array('text' => sprintf('Mana Leech %d%%', $manaA), 'cls' => 'is-stat');

	$spd = isset($attrs['speed']) ? (int)$attrs['speed'] : 0;
	if($spd != 0)
		$badges[] = array('text' => ($spd > 0 ? '+' : '') . $spd . ' Speed', 'cls' => 'is-util');

	$absorbScore = 0;
	$absList = array();
	foreach($absorbMap as $ak => $aLbl)
	{
		if(!empty($attrs[$ak]))
		{
			$av = (int)$attrs[$ak];
			$absorbScore += $av;
			$absList[] = $aLbl . ' ' . ($av > 0 ? '+' : '') . $av . '%';
		}
	}
	if(count($absList) > 0)
		$badges[] = array('text' => 'Prot: ' . implode(', ', $absList), 'cls' => 'is-prot');

	$imbui = isset($attrs['imbuingslots']) ? (int)$attrs['imbuingslots'] : 0;
	if($imbui > 0)
		$badges[] = array('text' => 'Imbuements: ' . $imbui, 'cls' => 'is-util');

	$vol = isset($attrs['containersize']) ? (int)$attrs['containersize'] : 0;
	if($vol > 0)
		$badges[] = array('text' => 'Slots: ' . $vol, 'cls' => 'is-util');

	$chg = isset($attrs['charges']) ? (int)$attrs['charges'] : 0;
	if($chg > 0)
		$badges[] = array('text' => 'Cargas: ' . $chg, 'cls' => 'is-util');

	$dur = isset($attrs['duration']) ? (int)$attrs['duration'] : 0;
	if($dur > 0)
		$badges[] = array('text' => 'Duração: ' . ha_format_duration($dur), 'cls' => 'is-util');

	if(!empty($attrs['healthgain']) || !empty($attrs['managain']))
	{
		$rgParts = array();
		if(!empty($attrs['healthgain'])) $rgParts[] = '+' . (int)$attrs['healthgain'] . ' HP';
		if(!empty($attrs['managain'])) $rgParts[] = '+' . (int)$attrs['managain'] . ' MP';
		$badges[] = array('text' => 'Regen: ' . implode(' / ', $rgParts), 'cls' => 'is-stat');
	}
	if(!empty($attrs['manashield']))
		$badges[] = array('text' => 'Mana Shield', 'cls' => 'is-util');

	$wOz = isset($attrs['weight']) ? ((int)$attrs['weight'] / 100.0) : 0;
	if($wOz > 0)
		$badges[] = array('text' => number_format($wOz, 2, '.', '') . ' oz', 'cls' => 'is-wt');

	$it['statBadges'] = $badges;

	// Progressive sorting score inside category: weakest -> strongest
	$it['powerScore'] = ($reqLvl * 10000)
		+ (($atk + $elemDmg) * 65)
		+ ($arm * 55)
		+ (($def + $edef) * 28)
		+ ($ml * 90)
		+ ($skillsBonus * 75)
		+ ($critC + $critD * 2 + $lifeA + $manaA)
		+ ($absorbScore * 12)
		+ ($spd * 2)
		+ ($imbui * 15)
		+ ($vol * 5);
}
unset($it);

// Emit one Codex entry per (itemId, tier) so Multi-Tier items appear in every tier tab they belong to
$groupedItems = array();
foreach($categoryDefs as $cKey => $cMeta)
{
	$groupedItems[$cKey] = array();
}
foreach($affinityItems as $it)
{
	$k = isset($groupedItems[$it['catKey']]) ? $it['catKey'] : 'relics';
	$itTiers = !empty($it['tiers']) ? $it['tiers'] : array((int)$it['tier']);
	foreach($itTiers as $tNum)
	{
		$tNum = (int)$tNum;
		$tierCls = isset($it['tierClasses'][$tNum]) ? $it['tierClasses'][$tNum] : $it['classes'];
		$tierEnt = isset($it['entriesByTier'][$tNum]) ? $it['entriesByTier'][$tNum] : $it['entries'];
		if(!isset($tierCounts[$tNum])) $tierCounts[$tNum] = 0;
		if(!isset($tierPairs[$tNum])) $tierPairs[$tNum] = 0;
		$tierCounts[$tNum]++;
		$tierPairs[$tNum] += count($tierCls);
		$totalCatalogPairs += count($tierCls);

		$cardItem = $it;
		$cardItem['tier'] = $tNum;
		$cardItem['allTiers'] = $itTiers;
		$cardItem['classes'] = $tierCls;
		$cardItem['entries'] = $tierEnt;
		$groupedItems[$k][] = $cardItem;
	}
}
$uniqueItemsCount = count($affinityItems);
$totalCardsCount = array_sum($tierCounts);
foreach($groupedItems as $cKey => &$arr)
{
	usort($arr, function($a, $b) {
		if($a['reqLevel'] !== $b['reqLevel'])
			return ($a['reqLevel'] < $b['reqLevel']) ? -1 : 1;
		if($a['powerScore'] !== $b['powerScore'])
			return ($a['powerScore'] < $b['powerScore']) ? -1 : 1;
		if($a['tier'] !== $b['tier'])
			return ($a['tier'] < $b['tier']) ? -1 : 1;
		return ($a['id'] < $b['id']) ? -1 : ($a['id'] > $b['id'] ? 1 : 0);
	});
}
unset($arr);

$viewerAccountId = (isset($logged) && $logged && isset($account_logged) && $account_logged && method_exists($account_logged, 'isLoaded') && $account_logged->isLoaded())
	? (int)$account_logged->getId()
	: 0;
$viewerPageAccess = isset($group_id_of_acc_logged) ? (int)$group_id_of_acc_logged : 0;
$viewerAccountType = 1;
$isAdminView = false;

if($viewerAccountId > 0 && isset($SQL) && $SQL)
{
	try
	{
		$accRow = $SQL->query('SELECT `name`, `type`, `page_access` FROM `accounts` WHERE `id` = ' . $viewerAccountId . ' LIMIT 1')->fetch(PDO::FETCH_ASSOC);
		if($accRow)
		{
			$viewerPageAccess = max($viewerPageAccess, (int)$accRow['page_access']);
			$viewerAccountType = (int)$accRow['type'];
			$isOwner = class_exists('AdminPanel') && AdminPanel::isOwnerAccount($viewerAccountId, (string)$accRow['name']);
			$adminMinAccess = class_exists('AdminPanel') ? AdminPanel::PERM_ADMIN : 100;
			if($viewerPageAccess >= $adminMinAccess || $viewerAccountType >= 5 || $isOwner)
			{
				$isAdminView = true;
			}
		}
	}
	catch(PDOException $e) {}
}

// Regra de Sigilo: site mantém Poderes Ocultos em sigilo até o jogador dar Look in-game
// (Admin pode optar explicitamente por ?spoilers=1 se precisar auditar)
$showAdminSpoilers = $isAdminView && isset($_GET['spoilers']) && (string)$_GET['spoilers'] === '1';

$discoveredMap = array();
$discoveredPairsCount = 0;
if($viewerAccountId > 0 && isset($SQL) && $SQL)
{
	try
	{
		$SQL->query("CREATE TABLE IF NOT EXISTS `super_promo_discoveries` (
			`account_id` INT(11) NOT NULL,
			`item_id` INT(11) UNSIGNED NOT NULL,
			`vocation_id` TINYINT(3) UNSIGNED NOT NULL,
			`tier` TINYINT(3) UNSIGNED NOT NULL DEFAULT 1,
			`discovered_at` INT(11) UNSIGNED NOT NULL,
			PRIMARY KEY (`account_id`, `item_id`, `vocation_id`, `tier`),
			KEY `idx_spd_acc_voc` (`account_id`, `vocation_id`, `tier`),
			CONSTRAINT `fk_spd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

		$colChk = $SQL->query("SHOW COLUMNS FROM `super_promo_discoveries` LIKE 'tier'")->fetch(PDO::FETCH_ASSOC);
		if(!$colChk)
		{
			$SQL->query("ALTER TABLE `super_promo_discoveries` ADD COLUMN `tier` TINYINT(3) UNSIGNED NOT NULL DEFAULT 1 AFTER `vocation_id`");
			try {
				$SQL->query("ALTER TABLE `super_promo_discoveries` DROP PRIMARY KEY, ADD PRIMARY KEY (`account_id`, `item_id`, `vocation_id`, `tier`)");
			} catch(PDOException $e2) {}
			$migT2 = array();
			$migT3 = array();
			foreach($affinityItems as $mIid => $mIt)
			{
				if((int)$mIt['minTier'] === 2) $migT2[] = (int)$mIid;
				elseif((int)$mIt['minTier'] === 3) $migT3[] = (int)$mIid;
			}
			if(!empty($migT2))
				$SQL->query("UPDATE `super_promo_discoveries` SET `tier` = 2 WHERE `tier` = 1 AND `item_id` IN (" . implode(',', $migT2) . ")");
			if(!empty($migT3))
				$SQL->query("UPDATE `super_promo_discoveries` SET `tier` = 3 WHERE `tier` = 1 AND `item_id` IN (" . implode(',', $migT3) . ")");
		}

		$stmt = $SQL->prepare('SELECT `item_id`, `vocation_id`, `tier` FROM `super_promo_discoveries` WHERE `account_id` = ?');
		$stmt->execute(array($viewerAccountId));
		while($row = $stmt->fetch(PDO::FETCH_ASSOC))
		{
			$iid = (int)$row['item_id'];
			$vid = (int)$row['vocation_id'];
			$dtier = isset($row['tier']) ? max(1, (int)$row['tier']) : 1;
			if(isset($affinityItems[$iid]['entriesByTier'][$dtier][$vid]) && empty($discoveredMap[$iid][$dtier][$vid]))
			{
				$discoveredMap[$iid][$dtier][$vid] = true;
				$discoveredPairsCount++;
			}
		}
	}
	catch(PDOException $e) {}
}

$discoveryPct = $totalCatalogPairs > 0 ? round(($discoveredPairsCount / $totalCatalogPairs) * 100) : 0;

$main_content .= '
<style type="text/css">
.ha-wrap { font-family: Verdana, Arial, Helvetica, sans-serif; font-size: 12px; color: #2b2117; }
.ha-intro { background: #e9d6b5; border: 1px solid #8a7352; border-radius: 3px; padding: 12px; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; }
.ha-intro-copy { flex: 1 1 420px; line-height: 1.5; }
.ha-intro-title { font-size: 15px; font-weight: bold; color: #5a2800; margin-bottom: 4px; display: flex; flex-wrap: wrap; align-items: center; gap: 8px; }
.ha-admin-badge { display: inline-block; padding: 2px 8px; border-radius: 3px; background: #2d572c; color: #e8ffdc; border: 1px solid #1e3d1d; font-size: 10px; font-weight: bold; letter-spacing: 0.3px; text-decoration: none; }
.ha-codex-badge { display: inline-block; padding: 2px 8px; border-radius: 3px; background: #5a2800; color: #ffe08a; border: 1px solid #3a1a00; font-size: 10px; font-weight: bold; }
.ha-back-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; background: linear-gradient(to bottom, #7b614b, #543e2d); border: 1px solid #3d2405; border-radius: 3px; color: #ffe08a !important; font-weight: bold; font-size: 11px; text-decoration: none !important; white-space: nowrap; }
.ha-back-btn:hover { filter: brightness(1.12); }
.ha-tutorial-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; background: linear-gradient(to bottom, #1f6f43, #144d2e); border: 1px solid #0b331d; border-radius: 3px; color: #eafff2 !important; font-weight: bold; font-size: 11px; text-decoration: none !important; white-space: nowrap; }
.ha-tutorial-btn:hover { filter: brightness(1.12); }
.ha-intro-actions { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }

.ha-lore-card { background: linear-gradient(135deg, #3b2514 0%, #4e311a 60%, #2d1b0e 100%); border: 1px solid #8c6239; border-radius: 4px; padding: 11px 12px; margin-top: 10px; color: #f4e6cc; box-shadow: 0 2px 6px rgba(45, 27, 14, 0.18); }
.ha-lore-head { font-size: 12.5px; font-weight: bold; color: #ffe299; margin-bottom: 8px; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 6px; }
.ha-lore-sub { font-size: 10.5px; font-weight: normal; color: #e6cfa7; }
.ha-lore-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.ha-lore-pillar { background: rgba(25, 16, 9, 0.55); border: 1px solid rgba(200, 155, 84, 0.4); border-left: 3px solid #22c55e; border-radius: 3px; padding: 7px 9px; font-size: 11px; line-height: 1.45; color: #ead9b8; }
.ha-lore-pillar.is-t1 { border-left-color: #22c55e; }
.ha-lore-pillar.is-t2 { border-left-color: #a855f7; }
.ha-lore-pillar.is-t3 { border-left-color: #f59e0b; }
.ha-lore-pillar b { color: #ffe299; }
.ha-lore-pillar-title { font-weight: bold; color: #86efac; font-size: 11.5px; margin-bottom: 3px; }
.ha-lore-pillar.is-t1 .ha-lore-pillar-title { color: #86efac; }
.ha-lore-pillar.is-t2 .ha-lore-pillar-title { color: #e9d5ff; }
.ha-lore-pillar.is-t3 .ha-lore-pillar-title { color: #fde68a; }

.ha-filters { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 10px; margin-bottom: 12px; display: flex; flex-direction: column; gap: 8px; }
.ha-filter-row { display: flex; flex-wrap: wrap; align-items: center; gap: 5px; }
.ha-filter-lbl { font-weight: bold; font-size: 11px; color: #5a2800; min-width: 90px; }
.ha-pill { padding: 4px 10px; border: 1px solid #6b4e35; background: #e2cca8; color: #3a2614; border-radius: 3px; font-family: Verdana, Arial, sans-serif; font-size: 10px; font-weight: bold; cursor: pointer; transition: filter .12s ease; }
.ha-pill:hover { filter: brightness(0.95); }
.ha-pill.is-active { background: #5a2800; color: #ffe08a; border-color: #2b1d12; }
.ha-pill[data-ha-tier="1"].is-active { background: #14532d; color: #bbf7d0; border-color: #16a34a; }
.ha-pill[data-ha-tier="2"].is-active { background: #4c1d95; color: #f3e8ff; border-color: #7e22ce; }
.ha-pill[data-ha-tier="3"].is-active { background: linear-gradient(135deg, #9a3412, #b45309); color: #fef3c7; border-color: #f59e0b; }
.ha-search { padding: 5px 8px; border: 1px solid #8a7352; border-radius: 3px; background: #fff9ee; font-family: Verdana, Arial, sans-serif; font-size: 11px; color: #2b2117; min-width: 205px; }
.ha-count { margin-left: auto; font-size: 11px; font-weight: bold; color: #5a2800; }

.ha-cat-section { margin-bottom: 14px; }
.ha-cat-section.is-hidden { display: none; }
.ha-cat-head { background: linear-gradient(to right, #5a381d, #734a27); border: 1px solid #3d2405; border-radius: 3px; padding: 6px 10px; margin-bottom: 8px; color: #ffe08a; font-weight: bold; font-size: 12px; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 6px; }
.ha-cat-count { font-size: 10px; font-weight: normal; background: rgba(0, 0, 0, 0.35); color: #f7ead2; padding: 2px 7px; border-radius: 999px; border: 1px solid rgba(255, 224, 138, 0.35); }

.ha-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 9px; }
.ha-card { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 9px; display: flex; gap: 10px; align-items: flex-start; }
.ha-card.is-hidden { display: none; }
.ha-card.is-discovered { border-color: #7d5b2b; box-shadow: inset 0 0 0 1px rgba(212, 168, 79, 0.35); }
.ha-sprite { width: 42px; height: 42px; background: #d4c0a1; border: 1px solid #8a7352; border-radius: 3px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
.ha-sprite img { width: 32px; height: 32px; image-rendering: pixelated; }
.ha-card-body { flex: 1; min-width: 0; }
.ha-item-name { font-weight: bold; font-size: 12px; color: #4a2100; margin-bottom: 3px; word-break: break-word; }
.ha-item-meta { font-size: 10px; color: #5f4d41; margin-bottom: 5px; display: flex; flex-wrap: wrap; align-items: center; gap: 4px; }
.ha-tier-badge { padding: 1px 6px; border-radius: 2px; font-size: 9px; font-weight: bold; border: 1px solid transparent; }
.ha-tier-badge.is-t1 { background: #14532d; color: #bbf7d0; border-color: #16a34a; }
.ha-tier-badge.is-t2 { background: #4c1d95; color: #f3e8ff; border-color: #7e22ce; }
.ha-tier-badge.is-t3 { background: linear-gradient(135deg, #9a3412, #b45309); color: #fef3c7; border-color: #f59e0b; }
.ha-tier-req { font-size: 9.5px; padding: 2px 6px; border-radius: 2px; margin-bottom: 5px; }
.ha-tier-req.is-t2 { color: #3b0764; background: #f3e8ff; border-left: 2px solid #9333ea; }
.ha-tier-req.is-t3 { color: #7c2d12; background: #fef3c7; border-left: 2px solid #f59e0b; }
.ha-dual-tag { background: #5a2800; color: #ffe08a; padding: 1px 5px; border-radius: 2px; font-size: 9px; font-weight: bold; }
.ha-mt-pill { display: inline-flex; align-items: center; gap: 3px; background: #1e1915; border: 1px solid #6b4e35; border-radius: 3px; padding: 1px 5px; font-size: 9px; font-weight: bold; color: #e2d5be; }
.ha-mt-dot { display: inline-block; padding: 0 3px; border-radius: 2px; font-size: 8.5px; font-weight: bold; opacity: 0.78; }
.ha-mt-dot.is-cur { opacity: 1; box-shadow: 0 0 0 1px rgba(255,255,255,0.45); }
.ha-mt-dot.is-t1 { background: #14532d; color: #bbf7d0; border: 1px solid #16a34a; }
.ha-mt-dot.is-t2 { background: #4c1d95; color: #f3e8ff; border: 1px solid #7e22ce; }
.ha-mt-dot.is-t3 { background: linear-gradient(135deg, #9a3412, #b45309); color: #fef3c7; border: 1px solid #f59e0b; }

.ha-base-attrs { display: flex; flex-wrap: wrap; gap: 3px; margin-bottom: 6px; }
.ha-attr-chip { display: inline-block; padding: 1px 5px; border-radius: 2px; font-size: 9.5px; font-weight: bold; background: #e5d2b3; color: #3a2614; border: 1px solid #b59a72; }
.ha-attr-chip.is-lvl { background: #dcfce7; color: #166534; border-color: #86efac; }
.ha-attr-chip.is-lvl-t2 { background: #f3e8ff; color: #581c87; border-color: #c084fc; }
.ha-attr-chip.is-lvl-t3 { background: #fef3c7; color: #9a3412; border-color: #f59e0b; }
.ha-attr-chip.is-off { background: #fde2e2; color: #7f1d1d; border-color: #fca5a5; }
.ha-attr-chip.is-arm { background: #e0e7ff; color: #1e3a8a; border-color: #a5b4fc; }
.ha-attr-chip.is-def { background: #e0f2fe; color: #075985; border-color: #7dd3fc; }
.ha-attr-chip.is-stat { background: #fef3c7; color: #78350f; border-color: #fcd34d; }
.ha-attr-chip.is-prot { background: #ecfccb; color: #365314; border-color: #bef264; }
.ha-attr-chip.is-wt { background: #ece2d2; color: #5f4d41; border-color: #c6b499; font-weight: normal; }

.ha-classes { display: flex; flex-wrap: wrap; gap: 4px; margin-bottom: 5px; }
.ha-class-badge { display: inline-block; padding: 2px 7px; border-radius: 2px; font-size: 9.5px; font-weight: bold; color: #ffffff; }
.ha-power-list { display: flex; flex-direction: column; gap: 4px; margin-bottom: 4px; }
.ha-power-box { background: #fff7e6; border: 1px solid #cbb28b; border-left: 3px solid #5a2800; border-radius: 2px; padding: 4px 6px; font-size: 10px; line-height: 1.4; color: #2b2117; }
.ha-power-box.is-hidden { display: none; }
.ha-power-head { display: flex; flex-wrap: wrap; align-items: center; gap: 4px; margin-bottom: 1px; }
.ha-power-cls { font-size: 9px; font-weight: bold; color: #5a2800; text-transform: uppercase; letter-spacing: 0.2px; }
.ha-power-title { font-weight: bold; color: #3a1a00; }
.ha-power-desc { color: #3d3124; display: flex; flex-direction: column; gap: 2px; }
.ha-desc-line { line-height: 1.38; }
.ha-desc-tag { display: inline-block; font-weight: bold; color: #5a2800; background: #ecd8b8; padding: 0 3px; border-radius: 2px; font-size: 9.5px; }
.ha-desc-tag.is-tradeoff { color: #8c1d18; background: #f8d7da; }
.ha-mystery-note { font-size: 10px; color: #4e3b28; font-style: italic; background: #e4cfa9; border-left: 2px solid #8a6d3b; padding: 4px 6px; border-radius: 2px; }

@media screen and (max-width: 1060px) {
	.ha-grid { grid-template-columns: repeat(2, 1fr); }
	.ha-lore-grid { grid-template-columns: 1fr; }
}
@media screen and (max-width: 680px) {
	.ha-grid { grid-template-columns: 1fr; }
}
</style>

<div class="ha-wrap">
<div class="TableContainer">
	' . ha_caption_box('Codex de Afinidades Ocultas — Equipamentos por Categoria e Tier') . '
	<table class="Table1" cellpadding="0" cellspacing="0" width="100%">
		<tr>
			<td class="InnerTableContainer">
				<div class="ha-intro">
					<div class="ha-intro-copy">';

if($showAdminSpoilers)
{
	$main_content .= '
						<div class="ha-intro-title">
							<span>Codex Completo (Inspeção Admin)</span>
							<a href="?subtopic=hidden_affinities" class="ha-admin-badge">Ocultar Spoilers &times;</a>
						</div>
						Visualizando <b>' . $uniqueItemsCount . ' equipamentos</b> (' . $multiTierItemsCount . ' itens <b>Multi-Tier</b> em ' . $totalCardsCount . ' entradas de Tier) e todas as <b>' . $totalCatalogPairs . ' ressonâncias</b> ordenadas do mais fraco ao mais forte com atributos base sincronizados.';
}
elseif($viewerAccountId > 0)
{
	$main_content .= '
						<div class="ha-intro-title">
							<span>Codex de Afinidades da Sua Conta</span>
							<span class="ha-codex-badge">' . $discoveredPairsCount . ' / ' . $totalCatalogPairs . ' reveladas (' . $discoveryPct . '%)</span>';
	if($isAdminView)
		$main_content .= ' <a href="?subtopic=hidden_affinities&amp;spoilers=1" class="ha-admin-badge">Modo Admin: Ver Spoilers</a>';
	$main_content .= '
						</div>
						Os <b>' . $uniqueItemsCount . ' equipamentos</b> (' . $multiTierItemsCount . ' com evolução <b>Multi-Tier</b> entre T1/T2/T3) exibem seus <b>atributos base reais</b>. Por sigilo, os <b>Poderes Ocultos</b> de cada Tier permanecem secretos no site e só são gravados no Codex quando você dá <b>Look</b> in-game com o respectivo Tier ativo!';
}
else
{
	$main_content .= '
						<div class="ha-intro-title">Codex de Equipamentos Despertáveis (Sigilo Preservado)</div>
						Confira os <b>' . $uniqueItemsCount . ' equipamentos</b> (' . $multiTierItemsCount . ' itens <b>Multi-Tier</b> que evoluem entre Tiers 1, 2 e 3) separados por categoria e ordenados progressivamente com seus <b>atributos base reais</b>.<br>
						<b style="color:#7a1c1c;">Poderes Ocultos Secretos:</b> Os efeitos despertáveis continuam ocultos no site e são revelados por Tier apenas ao dar <b>Look</b> no item in-game após ascender (<a href="?subtopic=accountmanagement">faça login</a> para ver os que você já descobriu).';
}

$main_content .= '
					</div>
					<div class="ha-intro-actions">
						<a href="?subtopic=super_promotions&amp;tab=tier2#tier2-quest" class="ha-tutorial-btn">Quests Tier 2 (550+) &amp; Tier 3 (700+) &rarr;</a>
						<a href="?subtopic=super_promotions" class="ha-back-btn">&larr; Voltar para Super Promoções</a>
					</div>
				</div>
				<div class="ha-lore-card">
					<div class="ha-lore-head">
						<span>Estrutura em 3 Tiers &mdash; Progressão Completa das Super Classes</span>
						<span class="ha-lore-sub">T1 (&lt; Nv. 300) Automático &bull; T2 (300–400) Lv. 550+ &bull; T3 (401+) Lv. 700+</span>
					</div>
					<div class="ha-lore-grid">
						<div class="ha-lore-pillar is-t1">
							<div class="ha-lore-pillar-title">1. Despertar Inicial (Tier 1 &bull; &lt; Lv. 300)</div>
							São <b>' . (int)$tierCounts[1] . ' equipamentos</b> (' . (int)$tierPairs[1] . ' ressonâncias) clássicos abaixo do Nível 300. Liberados <b>automaticamente</b> assim que você ascender para uma Super Classe (Lv. 400+).
						</div>
						<div class="ha-lore-pillar is-t2">
							<div class="ha-lore-pillar-title">2. Despertar Primordial (Tier 2 &bull; Lv. 300–400)</div>
							São <b>' . (int)$tierCounts[2] . ' relíquias</b> (' . (int)$tierPairs[2] . ' ressonâncias — <i>Falcon, Eldritch, Naga, Soul War, Primal &amp; Monk</i>). Exigem Super Classe + <b>Nível 550+</b> + Quest <span style="color:#e9d5ff;">{primordial}</span> em Thais.
						</div>
						<div class="ha-lore-pillar is-t3">
							<div class="ha-lore-pillar-title">3. Despertar Astral (Tier 3 &bull; Lv. 401+)</div>
							São <b>' . (int)$tierCounts[3] . ' artefatos supremos</b> (' . (int)$tierPairs[3] . ' ressonâncias — <i>Crypt, Sanguine &amp; Moonsilver</i>). Exigem Tier 2 ativo + <b>Nível 700+</b> + Quest solo <span style="color:#fde68a;">{astral}</span> em Thais.
						</div>
					</div>
				</div>
				<br>
				<div class="ha-filters">
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Tier:</span>
						<button type="button" class="ha-pill is-active" data-ha-tier="all" onclick="haSetTier(\'all\')">Todos (' . $uniqueItemsCount . ' itens / ' . $totalCardsCount . ' Tiers)</button>
						<button type="button" class="ha-pill" data-ha-tier="1" onclick="haSetTier(\'1\')">Tier 1 &mdash; &lt; Lv. 300 (' . (int)$tierCounts[1] . ')</button>
						<button type="button" class="ha-pill" data-ha-tier="2" onclick="haSetTier(\'2\')">Tier 2 &mdash; Primordial (' . (int)$tierCounts[2] . ')</button>
						<button type="button" class="ha-pill" data-ha-tier="3" onclick="haSetTier(\'3\')">Tier 3 &mdash; Astral (' . (int)$tierCounts[3] . ')</button>
					</div>
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Super Classe:</span>
						<button type="button" class="ha-pill is-active" data-ha-class="all" onclick="haSetClass(\'all\')">Todas (' . $totalCardsCount . ')</button>';

foreach($superClasses as $cid => $cinfo)
{
	$main_content .= '
						<button type="button" class="ha-pill" data-ha-class="' . (int)$cid . '" onclick="haSetClass(\'' . (int)$cid . '\')">' . htmlspecialchars($cinfo['name'], ENT_QUOTES, 'UTF-8') . ' (' . htmlspecialchars($cinfo['parent'], ENT_QUOTES, 'UTF-8') . ')</button>';
}

$main_content .= '
					</div>
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Categoria:</span>
						<button type="button" class="ha-pill is-active" data-ha-cat="all" onclick="haSetCat(\'all\')">Todas</button>';

foreach($categoryDefs as $cKey => $cMeta)
{
	if(count($groupedItems[$cKey]) === 0)
		continue;
	$main_content .= '
						<button type="button" class="ha-pill" data-ha-cat="' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . '" onclick="haSetCat(\'' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . '\')">' . htmlspecialchars($cMeta['short'], ENT_QUOTES, 'UTF-8') . ' (' . count($groupedItems[$cKey]) . ')</button>';
}

$main_content .= '
					</div>
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Busca &amp; Codex:</span>';

if($showAdminSpoilers)
{
	$main_content .= '
						<select id="haStateSelect" class="ha-search" style="min-width:175px;" onchange="haApplyFilters()">
							<option value="all">Todas as ressonâncias</option>
							<option value="multi">Apenas Múltiplas Classes</option>
							<option value="single">Apenas Classe Única</option>
						</select>';
}
elseif($viewerAccountId > 0)
{
	$main_content .= '
						<select id="haStateSelect" class="ha-search" style="min-width:175px;" onchange="haApplyFilters()">
							<option value="all">Codex: Todos os itens</option>
							<option value="discovered">Já Descobertos no Look</option>
							<option value="undiscovered">Ainda Ocultos</option>
						</select>';
}

$searchPlaceholder = $showAdminSpoilers ? 'Buscar item, poder ou atributo...' : ($viewerAccountId > 0 ? 'Buscar item, atributo ou poder descoberto...' : 'Buscar item pelo nome ou atributo...');
$main_content .= '
						<input type="text" id="haSearchInput" class="ha-search" placeholder="' . $searchPlaceholder . '" oninput="haApplyFilters()">
						<span id="haVisibleCount" class="ha-count">Exibindo ' . $totalCardsCount . ' de ' . $totalCardsCount . ' entradas (ordem crescente)</span>
					</div>
				</div>';

foreach($categoryDefs as $cKey => $cMeta)
{
	$catItems = $groupedItems[$cKey];
	if(count($catItems) === 0)
		continue;

	$main_content .= '
				<div class="ha-cat-section" data-cat-section="' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . '">
					<div class="ha-cat-head">
						<span>' . htmlspecialchars($cMeta['label'], ENT_QUOTES, 'UTF-8') . '</span>
						<span class="ha-cat-count" data-cat-count="1">' . count($catItems) . ' ' . (count($catItems) === 1 ? 'item' : 'itens') . ' &bull; Do mais fraco ao mais forte</span>
					</div>
					<div class="ha-grid">';

	foreach($catItems as $item)
	{
		$clsListStr = implode(',', $item['classes']);
		$clsCount = count($item['classes']);
		$resLabel = $clsCount >= 3 ? 'Ressonância Múltipla (' . $clsCount . ')' : ($clsCount === 2 ? 'Ressonância Dupla' : '');

		$revealedClasses = array();
		$hiddenClassesCount = 0;
		$searchBlobParts = array($item['name'], $cMeta['label']);
		foreach($item['statBadges'] as $sb)
		{
			$searchBlobParts[] = $sb['text'];
		}

		$itemTier = isset($item['tier']) ? (int)$item['tier'] : 1;
		$allTiers = !empty($item['allTiers']) ? $item['allTiers'] : array($itemTier);
		$minItemTier = (int)$allTiers[0];
		foreach($item['classes'] as $vocId)
		{
			$isVocDiscovered = $viewerAccountId > 0 && !empty($discoveredMap[$item['id']][$itemTier][$vocId]);
			if($showAdminSpoilers || $isVocDiscovered)
			{
				$revealedClasses[] = $vocId;
				if(isset($item['entries'][$vocId]))
				{
					$searchBlobParts[] = $item['entries'][$vocId]['power'];
					$searchBlobParts[] = $item['entries'][$vocId]['desc'];
				}
			}
			else
			{
				$hiddenClassesCount++;
			}
		}

		$hasAnyDiscovered = !$showAdminSpoilers && count($revealedClasses) > 0;
		$stateAttr = $showAdminSpoilers
			? ($clsCount > 1 ? 'multi' : 'single')
			: ($hasAnyDiscovered ? 'discovered' : 'undiscovered');
		$revealedClsStr = implode(',', $revealedClasses);
		$searchBlobRaw = implode(' ', $searchBlobParts);
		$searchBlob = function_exists('mb_strtolower') ? mb_strtolower($searchBlobRaw, 'UTF-8') : strtolower($searchBlobRaw);

		$isEvolvedCard = ($minItemTier < $itemTier);
		if($itemTier === 3)
			$tierBadgeHtml = '<span class="ha-tier-badge is-t3">' . ($isEvolvedCard ? 'TIER 3 &bull; Evolução Astral' : 'TIER 3 &bull; Lv. 401+') . '</span>';
		elseif($itemTier === 2)
			$tierBadgeHtml = '<span class="ha-tier-badge is-t2">' . ($isEvolvedCard ? 'TIER 2 &bull; Evolução Primordial' : 'TIER 2 &bull; Lv. 300–400') . '</span>';
		else
			$tierBadgeHtml = '<span class="ha-tier-badge is-t1">TIER 1 &bull; &lt;300</span>';

		$multiTierHtml = '';
		if(count($allTiers) > 1)
		{
			$dots = array();
			foreach($allTiers as $mtVal)
			{
				$mtVal = (int)$mtVal;
				$curCls = ($mtVal === $itemTier) ? ' is-cur' : '';
				$dots[] = '<span class="ha-mt-dot is-t' . $mtVal . $curCls . '">T' . $mtVal . '</span>';
			}
			$multiTierHtml = '<span class="ha-mt-pill" title="Equipamento Multi-Tier: ativa sempre o maior Tier desbloqueado no personagem">' . implode(' &bull; ', $dots) . '</span>';
		}

		$tierReqHtml = '';
		if($itemTier === 3)
			$tierReqHtml = '<div class="ha-tier-req is-t3">' . ($isEvolvedCard ? 'Evolução Astral: substitui a forma anterior apenas com Quest Tier 2 + Nível 700+ E concluindo a Quest {astral} em Thais.' : 'Despertar Astral: requer Quest Tier 2 + Nível 700+ e concluir a Quest {astral} em Thais.') . '</div>';
		elseif($itemTier === 2)
			$tierReqHtml = '<div class="ha-tier-req is-t2">' . ($isEvolvedCard ? 'Evolução Primordial: substitui o Tier 1 apenas com Nível 550+ E concluindo a Quest {primordial} em Thais.' : 'Despertar Primordial: requer Super Classe + Nível 550+ e concluir a Quest {primordial} em Thais.') . '</div>';

		$main_content .= '
						<div class="ha-card' . ($hasAnyDiscovered ? ' is-discovered' : '') . '" data-tier="' . $itemTier . '" data-classes="' . htmlspecialchars($clsListStr, ENT_QUOTES, 'UTF-8') . '" data-revealed-classes="' . htmlspecialchars($revealedClsStr, ENT_QUOTES, 'UTF-8') . '" data-state="' . htmlspecialchars($stateAttr, ENT_QUOTES, 'UTF-8') . '" data-cat="' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . '" data-name="' . htmlspecialchars($searchBlob, ENT_QUOTES, 'UTF-8') . '">
							<div class="ha-sprite"><img src="' . htmlspecialchars(ha_item_img_url((int)$item['id']), ENT_QUOTES, 'UTF-8') . '" width="32" height="32" alt="' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '"></div>
							<div class="ha-card-body">
								<div class="ha-item-name">' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '</div>
								<div class="ha-item-meta">
									' . $tierBadgeHtml
									. $multiTierHtml
									. ($resLabel !== '' ? '<span class="ha-dual-tag">' . htmlspecialchars($resLabel, ENT_QUOTES, 'UTF-8') . '</span>' : '') . '
								</div>
								' . $tierReqHtml . '
								<div class="ha-base-attrs">';

		foreach($item['statBadges'] as $sb)
		{
			$main_content .= '<span class="ha-attr-chip ' . htmlspecialchars($sb['cls'], ENT_QUOTES, 'UTF-8') . '">' . htmlspecialchars($sb['text'], ENT_QUOTES, 'UTF-8') . '</span>';
		}

		$main_content .= '
								</div>
								<div class="ha-classes">';

		foreach($item['classes'] as $vocId)
		{
			$cinfo = $superClasses[$vocId];
			$badgeMark = ($viewerAccountId > 0 && !empty($discoveredMap[$item['id']][$itemTier][$vocId])) ? ' &#10003;' : '';
			$main_content .= '<span class="ha-class-badge" style="background:' . htmlspecialchars($cinfo['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($cinfo['name'], ENT_QUOTES, 'UTF-8') . $badgeMark . '</span>';
		}

		$main_content .= '
								</div>';

		if(count($revealedClasses) > 0)
		{
			$main_content .= '
								<div class="ha-power-list">';
			foreach($revealedClasses as $vocId)
			{
				$cinfo = $superClasses[$vocId];
				$entryData = isset($item['entries'][$vocId]) ? $item['entries'][$vocId] : array('power' => '', 'desc' => '');
				$powTitle = $entryData['power'] !== '' ? $entryData['power'] : 'Afinidade Despertada';
				$powDesc = $entryData['desc'] !== '' ? $entryData['desc'] : 'Consulte in-game via Look.';
				$main_content .= '
									<div class="ha-power-box" data-power-voc="' . (int)$vocId . '" style="border-left-color:' . htmlspecialchars($cinfo['color'], ENT_QUOTES, 'UTF-8') . ';">
										<div class="ha-power-head">
											<span class="ha-power-cls" style="color:' . htmlspecialchars($cinfo['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($cinfo['name'], ENT_QUOTES, 'UTF-8') . ':</span>
											<span class="ha-power-title">' . htmlspecialchars($powTitle, ENT_QUOTES, 'UTF-8') . '</span>
										</div>
										<div class="ha-power-desc">' . ha_format_power_desc($powDesc) . '</div>
									</div>';
			}
			$main_content .= '
								</div>';
		}

		if($hiddenClassesCount > 0)
		{
			if(count($revealedClasses) === 0)
			{
				$mysteryMsg = $viewerAccountId > 0
					? 'Poder Oculto em sigilo — dê <b>Look</b> in-game com uma Super Classe compatível para revelá-lo.'
					: 'Poder Oculto em sigilo — revelado apenas via <b>Look</b> in-game (ou <a href="?subtopic=accountmanagement">faça login</a> após descobrir).';
			}
			else
			{
				$mysteryMsg = $hiddenClassesCount === 1
					? '+1 poder oculto de outra Super Classe ainda em sigilo — revele no <b>Look</b> in-game.'
					: '+' . $hiddenClassesCount . ' poderes ocultos de outras Super Classes ainda em sigilo — revele no <b>Look</b> in-game.';
			}
			$main_content .= '
								<div class="ha-mystery-note">' . $mysteryMsg . '</div>';
		}

		$main_content .= '
							</div>
						</div>';
	}

	$main_content .= '
					</div>
				</div>';
}

$main_content .= '
			</td>
		</tr>
	</table>
</div>
</div>

<script type="text/javascript">
var haSelectedClass = "all";
var haSelectedTier = "all";
var haSelectedCat = "all";
function haSetTier(val) {
	haSelectedTier = String(val);
	var btns = document.querySelectorAll(".ha-pill[data-ha-tier]");
	for (var i = 0; i < btns.length; i++) {
		btns[i].classList.toggle("is-active", btns[i].getAttribute("data-ha-tier") === haSelectedTier);
	}
	haApplyFilters();
}
function haSetClass(val) {
	haSelectedClass = String(val);
	var btns = document.querySelectorAll(".ha-pill[data-ha-class]");
	for (var i = 0; i < btns.length; i++) {
		btns[i].classList.toggle("is-active", btns[i].getAttribute("data-ha-class") === haSelectedClass);
	}
	haApplyFilters();
}
function haSetCat(val) {
	haSelectedCat = String(val);
	var btns = document.querySelectorAll(".ha-pill[data-ha-cat]");
	for (var i = 0; i < btns.length; i++) {
		btns[i].classList.toggle("is-active", btns[i].getAttribute("data-ha-cat") === haSelectedCat);
	}
	haApplyFilters();
}
function haApplyFilters() {
	var stateEl = document.getElementById("haStateSelect");
	var searchEl = document.getElementById("haSearchInput");
	var stateVal = stateEl ? stateEl.value : "all";
	var query = searchEl ? searchEl.value.toLowerCase().trim() : "";
	var totalCards = 0;
	var visible = 0;

	var sections = document.querySelectorAll(".ha-cat-section[data-cat-section]");
	for (var s = 0; s < sections.length; s++) {
		var sec = sections[s];
		var secCat = sec.getAttribute("data-cat-section") || "";
		var okCat = (haSelectedCat === "all") || (secCat === haSelectedCat);
		var secVisible = 0;
		var cards = sec.querySelectorAll(".ha-card");
		for (var i = 0; i < cards.length; i++) {
			totalCards++;
			var card = cards[i];
			var itemTier = card.getAttribute("data-tier") || "1";
			var clsAttr = card.getAttribute("data-classes") || "";
			var clsArr = clsAttr ? clsAttr.split(",") : [];
			var revAttr = card.getAttribute("data-revealed-classes") || "";
			var revArr = revAttr ? revAttr.split(",") : [];
			var itemState = card.getAttribute("data-state") || "";
			var itemName = card.getAttribute("data-name") || "";
			var okTier = (haSelectedTier === "all") || (itemTier === haSelectedTier);
			var okClass = (haSelectedClass === "all") || (clsArr.indexOf(haSelectedClass) !== -1);
			var okName = (query === "") || (itemName.indexOf(query) !== -1);
			var okState = true;
			if (stateVal === "discovered") {
				okState = (haSelectedClass === "all") ? (revArr.length > 0) : (revArr.indexOf(haSelectedClass) !== -1);
			} else if (stateVal === "undiscovered") {
				okState = (haSelectedClass === "all") ? (revArr.length === 0) : (okClass && revArr.indexOf(haSelectedClass) === -1);
			} else if (stateVal !== "all") {
				okState = (itemState === stateVal);
			}
			if (okCat && okTier && okClass && okState && okName) {
				card.classList.remove("is-hidden");
				var pBoxes = card.querySelectorAll(".ha-power-box");
				for (var j = 0; j < pBoxes.length; j++) {
					var pVoc = pBoxes[j].getAttribute("data-power-voc") || "";
					pBoxes[j].classList.toggle("is-hidden", !(haSelectedClass === "all" || pVoc === haSelectedClass));
				}
				visible++;
				secVisible++;
			} else {
				card.classList.add("is-hidden");
			}
		}
		sec.classList.toggle("is-hidden", secVisible === 0);
		var cntBadge = sec.querySelector("[data-cat-count]");
		if (cntBadge) {
			cntBadge.textContent = secVisible + (secVisible === 1 ? " item" : " itens") + " \u2022 Do mais fraco ao mais forte";
		}
	}

	var cntEl = document.getElementById("haVisibleCount");
	if (cntEl) {
		cntEl.textContent = "Exibindo " + visible + " de " + totalCards + " entradas (ordem crescente)";
	}
}
</script>
';
?>
