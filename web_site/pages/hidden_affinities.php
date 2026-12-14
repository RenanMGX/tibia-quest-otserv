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

$superClasses = array(
	11 => array('name' => 'Inferno Sorcerer', 'parent' => 'MS', 'color' => '#d9480f'),
	12 => array('name' => 'Void Sorcerer',         'parent' => 'MS', 'color' => '#6b21a8'),
	13 => array('name' => 'Terra Druid',   'parent' => 'ED', 'color' => '#1e7e34'),
	14 => array('name' => 'Frost Druid',   'parent' => 'ED', 'color' => '#0b7285'),
	15 => array('name' => 'Holy Paladin',   'parent' => 'RP', 'color' => '#b45309'),
	16 => array('name' => 'Iron Paladin',     'parent' => 'RP', 'color' => '#6d4c41'),
	17 => array('name' => 'Blood Knight',   'parent' => 'EK', 'color' => '#a92222'),
	18 => array('name' => 'Templar Knight',    'parent' => 'EK', 'color' => '#9a6b06')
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
	'EXTRAS'                 => 'Relíquias & Trinca Lunar'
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

		foreach($lines as $line)
		{
			if(preg_match('/^\s*--\s*===\s*(.+?)\s*===/', $line, $mCat))
			{
				$rawCat = trim($mCat[1]);
				$currentCat = isset($categoryLabels[$rawCat]) ? $categoryLabels[$rawCat] : $rawCat;
				continue;
			}
			if(preg_match('/^\t\[(\d+)\]\s*=\s*\{\s*(?:--\s*(.+?))?\s*$/', $line, $mItem))
			{
				$currentItemId = (int)$mItem[1];
				$rawName = isset($mItem[2]) ? trim(preg_replace('/\s*\([^)]*\)\s*$/', '', $mItem[2])) : ('Item #' . $currentItemId);
				$affinityItems[$currentItemId] = array(
					'id' => $currentItemId,
					'name' => $rawName !== '' ? $rawName : ('Item #' . $currentItemId),
					'category' => $currentCat,
					'classes' => array()
				);
				continue;
			}
			if($currentItemId !== null && preg_match('/^\t\t\[(1[1-8])\]\s*=\s*\{/', $line, $mVoc))
			{
				$vocId = (int)$mVoc[1];
				if(isset($superClasses[$vocId]) && !in_array($vocId, $affinityItems[$currentItemId]['classes'], true))
				{
					$affinityItems[$currentItemId]['classes'][] = $vocId;
				}
				continue;
			}
			if(preg_match('/^\t\}\s*,?\s*$/', $line))
			{
				$currentItemId = null;
			}
		}
	}
}

$usedCategories = array();
foreach($affinityItems as $it)
{
	$usedCategories[$it['category']] = true;
}

$main_content .= '
<style type="text/css">
.ha-wrap { font-family: Verdana, Arial, Helvetica, sans-serif; font-size: 12px; color: #2b2117; }
.ha-intro { background: #e9d6b5; border: 1px solid #8a7352; border-radius: 3px; padding: 12px; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; }
.ha-intro-copy { flex: 1 1 420px; line-height: 1.5; }
.ha-intro-title { font-size: 15px; font-weight: bold; color: #5a2800; margin-bottom: 4px; }
.ha-back-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; background: linear-gradient(to bottom, #7b614b, #543e2d); border: 1px solid #3d2405; border-radius: 3px; color: #ffe08a !important; font-weight: bold; font-size: 11px; text-decoration: none !important; white-space: nowrap; }
.ha-back-btn:hover { filter: brightness(1.12); }

.ha-filters { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 10px; margin-bottom: 10px; display: flex; flex-direction: column; gap: 8px; }
.ha-filter-row { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
.ha-filter-lbl { font-weight: bold; font-size: 11px; color: #5a2800; min-width: 85px; }
.ha-pill { padding: 4px 10px; border: 1px solid #6b4e35; background: #e2cca8; color: #3a2614; border-radius: 3px; font-family: Verdana, Arial, sans-serif; font-size: 10px; font-weight: bold; cursor: pointer; transition: filter .12s ease; }
.ha-pill:hover { filter: brightness(0.95); }
.ha-pill.is-active { background: #5a2800; color: #ffe08a; border-color: #2b1d12; }
.ha-search { padding: 5px 8px; border: 1px solid #8a7352; border-radius: 3px; background: #fff9ee; font-family: Verdana, Arial, sans-serif; font-size: 11px; color: #2b2117; min-width: 220px; }
.ha-count { margin-left: auto; font-size: 11px; font-weight: bold; color: #5a2800; }

.ha-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 9px; }
.ha-card { background: #f1e0c6; border: 1px solid #9e8462; border-radius: 3px; padding: 9px; display: flex; gap: 10px; align-items: flex-start; }
.ha-card.is-hidden { display: none; }
.ha-sprite { width: 42px; height: 42px; background: #d4c0a1; border: 1px solid #8a7352; border-radius: 3px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
.ha-sprite img { width: 32px; height: 32px; image-rendering: pixelated; }
.ha-card-body { flex: 1; min-width: 0; }
.ha-item-name { font-weight: bold; font-size: 12px; color: #4a2100; margin-bottom: 2px; word-break: break-word; }
.ha-item-meta { font-size: 10px; color: #5f4d41; margin-bottom: 6px; display: flex; flex-wrap: wrap; align-items: center; gap: 5px; }
.ha-dual-tag { background: #5a2800; color: #ffe08a; padding: 1px 5px; border-radius: 2px; font-size: 9px; font-weight: bold; }
.ha-classes { display: flex; flex-wrap: wrap; gap: 4px; margin-bottom: 5px; }
.ha-class-badge { display: inline-block; padding: 2px 7px; border-radius: 2px; font-size: 10px; font-weight: bold; color: #ffffff; }
.ha-mystery-note { font-size: 10px; color: #4e3b28; font-style: italic; background: #e4cfa9; border-left: 2px solid #8a6d3b; padding: 3px 6px; border-radius: 2px; }

@media screen and (max-width: 1020px) {
	.ha-grid { grid-template-columns: repeat(2, 1fr); }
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
					<div class="ha-intro-copy">
						<div class="ha-intro-title">Descubra quais itens reagem à sua Super Classe</div>
						Abaixo estão listados os <b>' . count($affinityItems) . ' equipamentos</b> que possuem um poder secreto adormecido.<br>
						<b style="color:#7a1c1c;">Sem Spoilers:</b> O efeito exato permanece oculto — apenas personagens <b>já Super Promovidos</b> conseguem enxergar o selo <code>[Afinidade Oculta]</code> ao dar <b>Look</b> no item dentro do jogo!
					</div>
					<a href="?subtopic=super_promotions" class="ha-back-btn">&larr; Voltar para Super Promoções</a>
				</div>
				<br>
				<div class="ha-filters">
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
						</select>
						<input type="text" id="haSearchInput" class="ha-search" placeholder="Buscar item pelo nome..." oninput="haApplyFilters()">
						<span id="haVisibleCount" class="ha-count">Exibindo ' . count($affinityItems) . ' de ' . count($affinityItems) . ' itens</span>
					</div>
				</div>

				<div id="haGrid" class="ha-grid">';

foreach($affinityItems as $item)
{
	$clsListStr = implode(',', $item['classes']);
	$isDual = count($item['classes']) > 1;
	$main_content .= '
					<div class="ha-card" data-classes="' . htmlspecialchars($clsListStr, ENT_QUOTES, 'UTF-8') . '" data-cat="' . htmlspecialchars($item['category'], ENT_QUOTES, 'UTF-8') . '" data-name="' . htmlspecialchars(strtolower($item['name']), ENT_QUOTES, 'UTF-8') . '">
						<div class="ha-sprite"><img src="./images/items/' . (int)$item['id'] . '.gif" width="32" height="32" alt="' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '"></div>
						<div class="ha-card-body">
							<div class="ha-item-name">' . htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') . '</div>
							<div class="ha-item-meta">
								<span>' . htmlspecialchars($item['category'], ENT_QUOTES, 'UTF-8') . '</span>'
								. ($isDual ? '<span class="ha-dual-tag">Ressonância Dupla</span>' : '') . '
							</div>
							<div class="ha-classes">';

	foreach($item['classes'] as $vocId)
	{
		$cinfo = $superClasses[$vocId];
		$main_content .= '<span class="ha-class-badge" style="background:' . htmlspecialchars($cinfo['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($cinfo['name'], ENT_QUOTES, 'UTF-8') . '</span>';
	}

	$main_content .= '
							</div>
							<div class="ha-mystery-note">Poder oculto secreto — revele in-game no <b>Look</b> após ascender.</div>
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
	var searchEl = document.getElementById("haSearchInput");
	var catVal = catEl ? catEl.value : "all";
	var query = searchEl ? searchEl.value.toLowerCase().trim() : "";
	var cards = document.querySelectorAll(".ha-card");
	var visible = 0;
	for (var i = 0; i < cards.length; i++) {
		var card = cards[i];
		var clsAttr = card.getAttribute("data-classes") || "";
		var clsArr = clsAttr ? clsAttr.split(",") : [];
		var itemCat = card.getAttribute("data-cat") || "";
		var itemName = card.getAttribute("data-name") || "";
		var okClass = (haSelectedClass === "all") || (clsArr.indexOf(haSelectedClass) !== -1);
		var okCat = (catVal === "all") || (itemCat === catVal);
		var okName = (query === "") || (itemName.indexOf(query) !== -1);
		if (okClass && okCat && okName) {
			card.classList.remove("is-hidden");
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