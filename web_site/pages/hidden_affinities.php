<?php
if(!defined('INITIALIZED'))
	exit;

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

$superClasses = array(
	11 => array('name' => 'Inferno Sorcerer', 'parent' => 'MS', 'color' => '#d9480f'),
	12 => array('name' => 'Void Sorcerer',         'parent' => 'MS', 'color' => '#6b21a8'),
	13 => array('name' => 'Terra Druid',   'parent' => 'ED', 'color' => '#1e7e34'),
	14 => array('name' => 'Frost Druid',   'parent' => 'ED', 'color' => '#0b7285'),
	15 => array('name' => 'Holy Paladin',   'parent' => 'RP', 'color' => '#b45309'),
	16 => array('name' => 'Iron Paladin',     'parent' => 'RP', 'color' => '#6d4c41'),
	17 => array('name' => 'Blood Knight',   'parent' => 'EK', 'color' => '#a92222'),
	18 => array('name' => 'Templar Knight',    'parent' => 'EK', 'color' => '#9a6b06'),
	19 => array('name' => 'Tempest Sorcerer', 'parent' => 'MS', 'color' => '#0ea5e9'),
	22 => array('name' => 'Storm Monk',       'parent' => 'EM', 'color' => '#0284c7'),
	23 => array('name' => 'Jade Monk',        'parent' => 'EM', 'color' => '#059669')
);

$categoryLabels = array(
	'WANDS & RODS'           => 'Varinhas & Cajados',
	'ARMAS MELEE'            => 'Armas Corpo a Corpo',
	'ARCOS & MUNICOES'       => 'Arcos, Bestas & Munições',
	'ESCUDOS & SPELLBOOKS'   => 'Escudos & Spellbooks',
	'ELMOS'                  => 'Elmos',
	'ARMADURAS'              => 'Armaduras & Mantos',
	'CALCAS'                 => 'Calças',
	'BOTAS'                  => 'Botas',
	'ANEIS'                  => 'Anéis',
	'AMULETOS'               => 'Amuletos & Colares',
	'MOCHILAS'               => 'Mochilas',
	'EXTRAS'                 => 'Relíquias & Trinca Lunar',
	'TIER 2: LEVEL 300 (FALCON, ELDRITCH & NAGA)' => 'Tier 2: Nível 300 (Falcon, Eldritch & Naga)',
	'TIER 2: LEVEL 400 (SOUL WAR & PRIMAL)' => 'Tier 2: Nível 400 (Soul War & Primal)',
	'TIER 2: LEVEL 500-600 (SANGUINE & GRAND SANGUINE)' => 'Tier 2: Nível 500–600 (Sanguine & Grand Sanguine)',
	'EXPANSÃO: MONGE & NOVOS SETS (TIER 1 & TIER 2)' => 'Expansão: Monge, Soul War, Primal & Sanguine (Tier 1 & 2)'
);

$luaPaths = array(
	'/opt/otserver/data/lib/super_promotions.lua',
	__DIR__ . '/../../server/data/lib/super_promotions.lua'
);
$luaRaw = '';
foreach($luaPaths as $lp)
{
	if(@is_file($lp) && @is_readable($lp))
	{
		$luaRaw = @file_get_contents($lp);
		if($luaRaw !== false && strlen($luaRaw) > 0)
			break;
	}
}

$affinityItems = array();
$totalCatalogPairs = 0;
$tier1ItemsCount = 0;
$tier2ItemsCount = 0;
$tier1PairsCount = 0;
$tier2PairsCount = 0;
if($luaRaw)
{
	$luaUtf8 = function_exists('mb_convert_encoding')
		? mb_convert_encoding($luaRaw, 'UTF-8', 'ISO-8859-1')
		: utf8_encode($luaRaw);

	$startPos = strpos($luaUtf8, 'SuperPromotions.AFFINITY_ITEMS = {');
	$endPos = $startPos !== false ? strpos($luaUtf8, "\n}", $startPos) : false;
	if($startPos !== false)
	{
		$block = $endPos !== false
			? substr($luaUtf8, $startPos, $endPos - $startPos)
			: substr($luaUtf8, $startPos);

		$lines = preg_split('/\r\n|\r|\n/', $block);
		$currentCat = 'Equipamentos';
		$currentItemId = null;
		$currentVocId = null;

		foreach($lines as $line)
		{
			if(preg_match('/^\s*--\s*===\s*([^=]+?)\s*===\s*$/', $line, $mCat))
			{
				$rawCat = trim($mCat[1]);
				$currentCat = isset($categoryLabels[$rawCat]) ? $categoryLabels[$rawCat] : $rawCat;
				continue;
			}
			if(preg_match('/^\t\[(\d+)\]\s*=\s*\{\s*(?:--\s*(.+?))?\s*$/', $line, $mItem))
			{
				$currentItemId = (int)$mItem[1];
				$currentVocId = null;
				$rawName = isset($mItem[2]) ? trim(preg_replace('/\s*\([^)]*\)\s*$/', '', $mItem[2])) : ('Item #' . $currentItemId);
				$affinityItems[$currentItemId] = array(
					'id' => $currentItemId,
					'name' => $rawName !== '' ? $rawName : ('Item #' . $currentItemId),
					'category' => $currentCat,
					'tier' => 1,
					'classes' => array(),
					'entries' => array()
				);
				continue;
			}
			if($currentItemId !== null && $currentVocId === null && preg_match('/^\t\ttier\s*=\s*(\d+)/', $line, $mTier))
			{
				$affinityItems[$currentItemId]['tier'] = (int)$mTier[1];
				continue;
			}
			if($currentItemId !== null && preg_match('/^\t\t\[(1[1-9]|2[23])\]\s*=\s*\{/', $line, $mVoc))
			{
				$vocId = (int)$mVoc[1];
				if(isset($superClasses[$vocId]))
				{
					$currentVocId = $vocId;
					if(!in_array($vocId, $affinityItems[$currentItemId]['classes'], true))
					{
						$affinityItems[$currentItemId]['classes'][] = $vocId;
						$totalCatalogPairs++;
					}
					if(!isset($affinityItems[$currentItemId]['entries'][$vocId]))
					{
						$affinityItems[$currentItemId]['entries'][$vocId] = array(
							'power' => '',
							'desc' => ''
						);
					}
				}
				continue;
			}
			if($currentItemId !== null && $currentVocId !== null)
			{
				if(preg_match('/^\t\t\tpower\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $line, $mPower))
				{
					$affinityItems[$currentItemId]['entries'][$currentVocId]['power'] = stripcslashes($mPower[1]);
					continue;
				}
				if(preg_match('/^\t\t\tdesc\s*=\s*"((?:[^"\\\\]|\\\\.)*)"/', $line, $mDesc))
				{
					$affinityItems[$currentItemId]['entries'][$currentVocId]['desc'] = stripcslashes($mDesc[1]);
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
}

$usedCategories = array();
foreach($affinityItems as $it)
{
	$usedCategories[$it['category']] = true;
	if((int)$it['tier'] === 2)
	{
		$tier2ItemsCount++;
		$tier2PairsCount += count($it['classes']);
	}
	else
	{
		$tier1ItemsCount++;
		$tier1PairsCount += count($it['classes']);
	}
}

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

$discoveredMap = array();
$discoveredPairsCount = 0;
if(!$isAdminView && $viewerAccountId > 0 && isset($SQL) && $SQL)
{
	try
	{
		$SQL->query("CREATE TABLE IF NOT EXISTS `super_promo_discoveries` (
			`account_id` INT(11) NOT NULL,
			`item_id` INT(11) UNSIGNED NOT NULL,
			`vocation_id` TINYINT(3) UNSIGNED NOT NULL,
			`discovered_at` INT(11) UNSIGNED NOT NULL,
			PRIMARY KEY (`account_id`, `item_id`, `vocation_id`),
			KEY `idx_spd_acc_voc` (`account_id`, `vocation_id`),
			CONSTRAINT `fk_spd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

		$stmt = $SQL->prepare('SELECT `item_id`, `vocation_id` FROM `super_promo_discoveries` WHERE `account_id` = ?');
		$stmt->execute(array($viewerAccountId));
		while($row = $stmt->fetch(PDO::FETCH_ASSOC))
		{
			$iid = (int)$row['item_id'];
			$vid = (int)$row['vocation_id'];
			if(isset($affinityItems[$iid]['entries'][$vid]) && empty($discoveredMap[$iid][$vid]))
			{
				$discoveredMap[$iid][$vid] = true;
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
.ha-admin-badge { display: inline-block; padding: 2px 8px; border-radius: 3px; background: #2d572c; color: #e8ffdc; border: 1px solid #1e3d1d; font-size: 10px; font-weight: bold; letter-spacing: 0.3px; }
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
.ha-lore-pillar { background: rgba(25, 16, 9, 0.55); border: 1px solid rgba(200, 155, 84, 0.4); border-left: 3px solid #d4a44a; border-radius: 3px; padding: 7px 9px; font-size: 11px; line-height: 1.45; color: #ead9b8; }
.ha-lore-pillar b { color: #ffe299; }
.ha-lore-pillar-title { font-weight: bold; color: #ffd56b; font-size: 11.5px; margin-bottom: 3px; }

.ha-filters { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 10px; margin-bottom: 10px; display: flex; flex-direction: column; gap: 8px; }
.ha-filter-row { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
.ha-filter-lbl { font-weight: bold; font-size: 11px; color: #5a2800; min-width: 85px; }
.ha-pill { padding: 4px 10px; border: 1px solid #6b4e35; background: #e2cca8; color: #3a2614; border-radius: 3px; font-family: Verdana, Arial, sans-serif; font-size: 10px; font-weight: bold; cursor: pointer; transition: filter .12s ease; }
.ha-pill:hover { filter: brightness(0.95); }
.ha-pill.is-active { background: #5a2800; color: #ffe08a; border-color: #2b1d12; }
.ha-search { padding: 5px 8px; border: 1px solid #8a7352; border-radius: 3px; background: #fff9ee; font-family: Verdana, Arial, sans-serif; font-size: 11px; color: #2b2117; min-width: 210px; }
.ha-count { margin-left: auto; font-size: 11px; font-weight: bold; color: #5a2800; }

.ha-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 9px; }
.ha-card { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 9px; display: flex; gap: 10px; align-items: flex-start; }
.ha-card.is-hidden { display: none; }
.ha-card.is-discovered { border-color: #7d5b2b; box-shadow: inset 0 0 0 1px rgba(212, 168, 79, 0.35); }
.ha-sprite { width: 42px; height: 42px; background: #d4c0a1; border: 1px solid #8a7352; border-radius: 3px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
.ha-sprite img { width: 32px; height: 32px; image-rendering: pixelated; }
.ha-card-body { flex: 1; min-width: 0; }
.ha-item-name { font-weight: bold; font-size: 12px; color: #4a2100; margin-bottom: 2px; word-break: break-word; }
.ha-item-meta { font-size: 10px; color: #5f4d41; margin-bottom: 6px; display: flex; flex-wrap: wrap; align-items: center; gap: 5px; }
.ha-tier-badge { padding: 1px 6px; border-radius: 2px; font-size: 9px; font-weight: bold; border: 1px solid transparent; }
.ha-tier-badge.is-t1 { background: #e8cfa4; color: #4a2100; border-color: #b48a54; }
.ha-tier-badge.is-t2 { background: #14532d; color: #bbf7d0; border-color: #064e3b; }
.ha-tier2-req { font-size: 9.5px; color: #0f5132; background: #d1e7dd; border-left: 2px solid #198754; padding: 2px 6px; border-radius: 2px; margin-bottom: 4px; }
.ha-dual-tag { background: #5a2800; color: #ffe08a; padding: 1px 5px; border-radius: 2px; font-size: 9px; font-weight: bold; }
.ha-classes { display: flex; flex-wrap: wrap; gap: 4px; margin-bottom: 5px; }
.ha-class-badge { display: inline-block; padding: 2px 7px; border-radius: 2px; font-size: 10px; font-weight: bold; color: #ffffff; }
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
.ha-mystery-note { font-size: 10px; color: #4e3b28; font-style: italic; background: #e4cfa9; border-left: 2px solid #8a6d3b; padding: 3px 6px; border-radius: 2px; }

@media screen and (max-width: 1020px) {
	.ha-grid { grid-template-columns: repeat(2, 1fr); }
	.ha-lore-grid { grid-template-columns: 1fr; }
}
@media screen and (max-width: 660px) {
	.ha-grid { grid-template-columns: 1fr; }
}
</style>

<div class="ha-wrap">
<div class="TableContainer">
	' . ha_caption_box('Afinidades Ocultas — Catálogo de Equipamentos Despertáveis') . '
	<table class="Table1" cellpadding="0" cellspacing="0" width="100%">
		<tr>
			<td class="InnerTableContainer">
				<div class="ha-intro">
					<div class="ha-intro-copy">';

if($isAdminView)
{
	$main_content .= '
						<div class="ha-intro-title">
							<span>Catálogo Completo de Poderes Ocultos</span>
							<span class="ha-admin-badge">Modo Admin</span>
						</div>
						Visualizando integralmente os <b>' . count($affinityItems) . ' equipamentos</b> cujas forjas preservam potencial adormecido e todas as <b>' . $totalCatalogPairs . ' ressonâncias</b> extraíveis pela maestria das 11 Super Classes.';
}
elseif($viewerAccountId > 0)
{
	$main_content .= '
						<div class="ha-intro-title">
							<span>Codex de Afinidades da Sua Conta</span>
							<span class="ha-codex-badge">' . $discoveredPairsCount . ' / ' . $totalCatalogPairs . ' reveladas (' . $discoveryPct . '%)</span>
						</div>
						Abaixo estão os <b>' . count($affinityItems) . ' equipamentos</b> que guardam potencial adormecido em sua forja. Ao dar <b>Look</b> in-game com sua Super Classe, você extrai e grava essa ressonância permanentemente no Codex da sua conta!';
}
else
{
	$main_content .= '
						<div class="ha-intro-title">Descubra o potencial adormecido que sua Super Classe pode extrair</div>
						Abaixo estão listados os <b>' . count($affinityItems) . ' equipamentos</b> que preservam uma essência adormecida em sua forja &mdash; despertável apenas pela maestria de uma Super Classe compatível.<br>
						<b style="color:#7a1c1c;">Sem Spoilers:</b> <a href="?subtopic=accountmanagement">Faça login</a> ou dê <b>Look</b> no item in-game após ascender para extrair e consultar os poderes descobertos no Codex.';
}

$main_content .= '
					</div>
					<div class="ha-intro-actions">
						<a href="?subtopic=super_promotions&amp;tab=tier2#tier2-quest" class="ha-tutorial-btn">Tutorial: Despertar Primordial (Lv. 800+) &rarr;</a>
						<a href="?subtopic=super_promotions" class="ha-back-btn">&larr; Voltar para Super Promoções</a>
					</div>
				</div>
				<div class="ha-lore-card">
					<div class="ha-lore-head">
						<span>Crônica da Ressonância &mdash; Despertar Inicial &amp; Despertar Primordial</span>
						<span class="ha-lore-sub">Classificação Técnica: Tier 1 (&lt; Nv. 300) na Ascensão &bull; Tier 2 (Lv. 300+) no Despertar Primordial Lv. 800+</span>
					</div>
					<div class="ha-lore-grid">
						<div class="ha-lore-pillar">
							<div class="ha-lore-pillar-title">1. Despertar Inicial (Tier 1 &bull; &lt; Lv. 300)</div>
							São <b>' . $tier1ItemsCount . ' equipamentos</b> (' . $tier1PairsCount . ' ressonâncias) forjados abaixo do Nível 300. Ao ascender para uma Super Classe em <b>Archon Aurelius</b>, você desperta o potencial dessas relíquias <b>automaticamente</b> sem quest extra.
						</div>
						<div class="ha-lore-pillar">
							<div class="ha-lore-pillar-title">2. Relíquias Primordiais (Tier 2 &bull; Lv. 300+)</div>
							As <b>' . $tier2ItemsCount . ' peças endgame</b> de Nível 300+ (<i>Falcon, Eldritch, Naga, Soul War, Primal e Sanguine</i> &mdash; ' . $tier2PairsCount . ' ressonâncias) concentram energia primordial e ficam <b>inativas</b> até o despertar supremo.
						</div>
						<div class="ha-lore-pillar">
							<div class="ha-lore-pillar-title">3. Quest: Despertar Primordial (Nível 800+)</div>
							Somente uma <b>Super Classe no Nível 800+</b> que concluir o ritual do <b>Despertar Primordial</b> (fale <span style="color:#ffe299;">{primordial}</span> com <b>Archon Aurelius</b> no terraço sul de Thais: <code>32342, 32269, 6</code>) libera os itens 300+! <a href="?subtopic=super_promotions&amp;tab=tier2#tier2-quest" style="color:#86efac; font-weight:bold;">Abrir tutorial ilustrado com mapa e chefes &rarr;</a>
						</div>
					</div>
				</div>
				<br>
				<div class="ha-filters">
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Tier:</span>
						<button type="button" class="ha-pill is-active" data-ha-tier="all" onclick="haSetTier(\'all\')">Todos (' . count($affinityItems) . ')</button>
						<button type="button" class="ha-pill" data-ha-tier="1" onclick="haSetTier(\'1\')">Tier 1 &mdash; &lt; Lv. 300 (' . $tier1ItemsCount . ')</button>
						<button type="button" class="ha-pill" data-ha-tier="2" onclick="haSetTier(\'2\')">Tier 2 &mdash; Lv. 300+ (' . $tier2ItemsCount . ')</button>
					</div>
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Super Classe:</span>
						<button type="button" class="ha-pill is-active" data-ha-class="all" onclick="haSetClass(\'all\')">Todas (' . count($affinityItems) . ')</button>';

foreach($superClasses as $cid => $cinfo)
{
	$main_content .= '
						<button type="button" class="ha-pill" data-ha-class="' . (int)$cid . '" onclick="haSetClass(\'' . (int)$cid . '\')">' . htmlspecialchars($cinfo['name'], ENT_QUOTES, 'UTF-8') . ' (' . htmlspecialchars($cinfo['parent'], ENT_QUOTES, 'UTF-8') . ')</button>';
}

$main_content .= '
					</div>
					<div class="ha-filter-row">
						<span class="ha-filter-lbl">Slot / Tipo:</span>
						<select id="haCatSelect" class="ha-search" style="min-width:190px;" onchange="haApplyFilters()">
							<option value="all">Todas as categorias</option>';

foreach(array_keys($usedCategories) as $catName)
{
	$main_content .= '
							<option value="' . htmlspecialchars($catName, ENT_QUOTES, 'UTF-8') . '">' . htmlspecialchars($catName, ENT_QUOTES, 'UTF-8') . '</option>';
}

$main_content .= '
						</select>';

if($isAdminView)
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
							<option value="discovered">Apenas Descobertos</option>
							<option value="undiscovered">Ainda Ocultos</option>
						</select>';
}

$searchPlaceholder = $isAdminView ? 'Buscar item ou poder oculto...' : ($viewerAccountId > 0 ? 'Buscar item ou poder descoberto...' : 'Buscar item pelo nome...');
$main_content .= '
						<input type="text" id="haSearchInput" class="ha-search" placeholder="' . $searchPlaceholder . '" oninput="haApplyFilters()">
						<span id="haVisibleCount" class="ha-count">Exibindo ' . count($affinityItems) . ' de ' . count($affinityItems) . ' itens</span>
					</div>
				</div>

				<div id="haGrid" class="ha-grid">';

foreach($affinityItems as $item)
{
	$clsListStr = implode(',', $item['classes']);
	$clsCount = count($item['classes']);
	$resLabel = $clsCount >= 3 ? 'Ressonância Múltipla (' . $clsCount . ')' : ($clsCount === 2 ? 'Ressonância Dupla' : '');

	$revealedClasses = array();
	$hiddenClassesCount = 0;
	$searchBlobParts = array($item['name']);

	foreach($item['classes'] as $vocId)
	{
		$isVocDiscovered = !$isAdminView && $viewerAccountId > 0 && !empty($discoveredMap[$item['id']][$vocId]);
		if($isAdminView || $isVocDiscovered)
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

	$hasAnyDiscovered = !$isAdminView && count($revealedClasses) > 0;
	$stateAttr = $isAdminView
		? ($clsCount > 1 ? 'multi' : 'single')
		: ($hasAnyDiscovered ? 'discovered' : 'undiscovered');
	$revealedClsStr = implode(',', $revealedClasses);
	$searchBlobRaw = implode(' ', $searchBlobParts);
	$searchBlob = function_exists('mb_strtolower') ? mb_strtolower($searchBlobRaw, 'UTF-8') : strtolower($searchBlobRaw);

	$itemTier = isset($item['tier']) ? (int)$item['tier'] : 1;
	$tierBadgeHtml = $itemTier === 2
		? '<span class="ha-tier-badge is-t2">TIER 2 &bull; 300+</span>'
		: '<span class="ha-tier-badge is-t1">TIER 1 &bull; &lt;300</span>';

	$main_content .= '
					<div class="ha-card' . ($hasAnyDiscovered ? ' is-discovered' : '') . '" data-tier="' . $itemTier . '" data-classes="' . htmlspecialchars($clsListStr, ENT_QUOTES, 'UTF-8') . '" data-revealed-classes="' . htmlspecialchars($revealedClsStr, ENT_QUOTES, 'UTF-8') . '" data-state="' . htmlspecialchars($stateAttr, ENT_QUOTES, 'UTF-8') . '" data-cat="' . htmlspecialchars($item['category'], ENT_QUOTES, 'UTF-8') . '" data-name="' . htmlspecialchars($searchBlob, ENT_QUOTES, 'UTF-8') . '">
						<div class="ha-sprite"><img src="./images/items/' . (int)$item['id'] . '.gif" width="32" height="32" alt="' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '"></div>
						<div class="ha-card-body">
							<div class="ha-item-name">' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '</div>
							<div class="ha-item-meta">
								' . $tierBadgeHtml . '
								<span>' . htmlspecialchars($item['category'], ENT_QUOTES, 'UTF-8') . '</span>'
								. ($resLabel !== '' ? '<span class="ha-dual-tag">' . htmlspecialchars($resLabel, ENT_QUOTES, 'UTF-8') . '</span>' : '') . '
							</div>'
							. ($itemTier === 2 ? '<div class="ha-tier2-req">Despertar Primordial: Super Classe + Nível 800+ + Provação em Thais.</div>' : '') . '
							<div class="ha-classes">';

	foreach($item['classes'] as $vocId)
	{
		$cinfo = $superClasses[$vocId];
		$badgeMark = (!$isAdminView && $viewerAccountId > 0 && !empty($discoveredMap[$item['id']][$vocId])) ? ' &#10003;' : '';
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
				? 'Potencial adormecido secreto — dê <b>Look</b> in-game com uma Super Classe compatível para extraí-lo.'
				: 'Potencial adormecido secreto — <a href="?subtopic=accountmanagement">faça login</a> ou dê <b>Look</b> in-game após ascender para extraí-lo.';
		}
		else
		{
			$mysteryMsg = $hiddenClassesCount === 1
				? '+1 extração de outra Super Classe ainda adormecida — revele no <b>Look</b> in-game.'
				: '+' . $hiddenClassesCount . ' extrações de outras Super Classes ainda adormecidas — revele no <b>Look</b> in-game.';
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
			</td>
		</tr>
	</table>
</div>
</div>

<script type="text/javascript">
var haSelectedClass = "all";
var haSelectedTier = "all";
function haSetTier(val) {
	haSelectedTier = String(val);
	var btns = document.querySelectorAll(".ha-pill[data-ha-tier]");
	for (var i = 0; i < btns.length; i++) {
		if (btns[i].getAttribute("data-ha-tier") === haSelectedTier) {
			btns[i].classList.add("is-active");
		} else {
			btns[i].classList.remove("is-active");
		}
	}
	haApplyFilters();
}
function haSetClass(val) {
	haSelectedClass = String(val);
	var btns = document.querySelectorAll(".ha-pill[data-ha-class]");
	for (var i = 0; i < btns.length; i++) {
		if (btns[i].getAttribute("data-ha-class") === haSelectedClass) {
			btns[i].classList.add("is-active");
		} else {
			btns[i].classList.remove("is-active");
		}
	}
	haApplyFilters();
}
function haApplyFilters() {
	var catEl = document.getElementById("haCatSelect");
	var stateEl = document.getElementById("haStateSelect");
	var searchEl = document.getElementById("haSearchInput");
	var catVal = catEl ? catEl.value : "all";
	var stateVal = stateEl ? stateEl.value : "all";
	var query = searchEl ? searchEl.value.toLowerCase().trim() : "";
	var cards = document.querySelectorAll(".ha-card");
	var visible = 0;
	for (var i = 0; i < cards.length; i++) {
		var card = cards[i];
		var itemTier = card.getAttribute("data-tier") || "1";
		var clsAttr = card.getAttribute("data-classes") || "";
		var clsArr = clsAttr ? clsAttr.split(",") : [];
		var revAttr = card.getAttribute("data-revealed-classes") || "";
		var revArr = revAttr ? revAttr.split(",") : [];
		var itemState = card.getAttribute("data-state") || "";
		var itemCat = card.getAttribute("data-cat") || "";
		var itemName = card.getAttribute("data-name") || "";
		var okTier = (haSelectedTier === "all") || (itemTier === haSelectedTier);
		var okClass = (haSelectedClass === "all") || (clsArr.indexOf(haSelectedClass) !== -1);
		var okCat = (catVal === "all") || (itemCat === catVal);
		var okName = (query === "") || (itemName.indexOf(query) !== -1);
		var okState = true;
		if (stateVal === "discovered") {
			okState = (haSelectedClass === "all") ? (revArr.length > 0) : (revArr.indexOf(haSelectedClass) !== -1);
		} else if (stateVal === "undiscovered") {
			okState = (haSelectedClass === "all") ? (revArr.length === 0) : (okClass && revArr.indexOf(haSelectedClass) === -1);
		} else if (stateVal !== "all") {
			okState = (itemState === stateVal);
		}
		if (okTier && okClass && okCat && okState && okName) {
			card.classList.remove("is-hidden");
			var pBoxes = card.querySelectorAll(".ha-power-box");
			for (var j = 0; j < pBoxes.length; j++) {
				var pVoc = pBoxes[j].getAttribute("data-power-voc") || "";
				if (haSelectedClass === "all" || pVoc === haSelectedClass) {
					pBoxes[j].classList.remove("is-hidden");
				} else {
					pBoxes[j].classList.add("is-hidden");
				}
			}
			visible++;
		} else {
			card.classList.add("is-hidden");
		}
	}
	var cntEl = document.getElementById("haVisibleCount");
	if (cntEl) {
		cntEl.textContent = "Exibindo " + visible + " de " + cards.length + " itens";
	}
}
</script>
';
?>