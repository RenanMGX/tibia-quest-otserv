<?php
if (!defined('INITIALIZED')) {
	exit;
}

include_once __DIR__ . '/../config/updates_changelog.php';

$categories = getServerUpdatesCategories();
$allUpdates = getServerUpdatesFeed();

$selectedCat = isset($_GET['cat']) ? preg_replace('/[^a-z]/', '', strtolower((string)$_GET['cat'])) : '';
if ($selectedCat !== '' && !isset($categories[$selectedCat])) {
	$selectedCat = '';
}

$selectedMonth = isset($_GET['ym']) ? preg_replace('/[^0-9-]/', '', (string)$_GET['ym']) : '';

$availableMonths = array();
foreach ($allUpdates as $item) {
	$ym = substr((string)$item['date'], 0, 7);
	if ($ym !== '' && !in_array($ym, $availableMonths, true)) {
		$availableMonths[] = $ym;
	}
}
if ($selectedMonth !== '' && !in_array($selectedMonth, $availableMonths, true)) {
	$selectedMonth = '';
}

$filteredUpdates = array();
foreach ($allUpdates as $item) {
	if ($selectedCat !== '' && $item['category'] !== $selectedCat) {
		continue;
	}
	if ($selectedMonth !== '' && substr((string)$item['date'], 0, 7) !== $selectedMonth) {
		continue;
	}
	$filteredUpdates[] = $item;
}

$main_content .= getServerUpdatesCssOnce();
$main_content .= '<div class="su-wrap">';

$main_content .= '<div class="su-hero-bar">
	<div>
		<div class="su-hero-title">Novidades &amp; Hist&oacute;rico de Atualiza&ccedil;&otilde;es</div>
		<p class="su-hero-sub">Acompanhe aqui, por ordem cronol&oacute;gica e com imagens, todos os novos sistemas, expans&otilde;es, ajustes relevantes de balanceamento e melhorias de seguran&ccedil;a do servidor.</p>
	</div>
	<div>
		<a class="su-btn" href="index.php?subtopic=latestnews">&larr; Voltar para P&aacute;gina Inicial</a>
	</div>
</div>';

$main_content .= '<div class="su-filter-bar"><div class="su-filter-chips">';
$allActive = ($selectedCat === '') ? ' is-active' : '';
$monthQuery = ($selectedMonth !== '') ? '&amp;ym=' . urlencode($selectedMonth) : '';
$main_content .= '<a class="su-chip' . $allActive . '" href="?subtopic=updates' . $monthQuery . '">Todas (' . count($allUpdates) . ')</a>';
foreach ($categories as $cKey => $cMeta) {
	$cCount = 0;
	foreach ($allUpdates as $u) {
		if ($u['category'] === $cKey) {
			$cCount++;
		}
	}
	$cls = ($selectedCat === $cKey) ? ' is-active' : '';
	$main_content .= '<a class="su-chip' . $cls . '" href="?subtopic=updates&amp;cat=' . htmlspecialchars($cKey, ENT_QUOTES, 'UTF-8') . $monthQuery . '">' . htmlspecialchars($cMeta['label'], ENT_QUOTES, 'UTF-8') . ' (' . $cCount . ')</a>';
}
$main_content .= '</div>';

$main_content .= '<form method="get" action="index.php" style="margin:0; display:flex; align-items:center; gap:6px; font-size:11px;">';
$main_content .= '<input type="hidden" name="subtopic" value="updates">';
if ($selectedCat !== '') {
	$main_content .= '<input type="hidden" name="cat" value="' . htmlspecialchars($selectedCat, ENT_QUOTES, 'UTF-8') . '">';
}
$main_content .= '<label for="su-ym-select"><b>Per&iacute;odo:</b></label>';
$main_content .= '<select id="su-ym-select" name="ym" onchange="this.form.submit()" style="font-size:11px; padding:3px 6px; border:1px solid #a8865c; background:#fbf2e3; border-radius:3px;">';
$main_content .= '<option value="">Todas as datas</option>';
foreach ($availableMonths as $ym) {
	$parts = explode('-', $ym);
	$labelYm = count($parts) === 2 ? ($parts[1] . '/' . $parts[0]) : $ym;
	$sel = ($selectedMonth === $ym) ? ' selected="selected"' : '';
	$main_content .= '<option value="' . htmlspecialchars($ym, ENT_QUOTES, 'UTF-8') . '"' . $sel . '>' . htmlspecialchars($labelYm, ENT_QUOTES, 'UTF-8') . '</option>';
}
$main_content .= '</select></form></div>';

if (!empty($filteredUpdates)) {
	$main_content .= '<div class="su-history-strip" style="margin-bottom:12px;">
		<div class="su-history-head">
			<strong>&Iacute;ndice Cronol&oacute;gico (' . count($filteredUpdates) . ' registro(s))</strong>
			<span style="font-size:10px; color:#5a2800;">Clique em qualquer data para ir direto &agrave; novidade</span>
		</div>
		<ul class="su-history-list">';
	foreach ($filteredUpdates as $item) {
		$cMeta = isset($categories[$item['category']]) ? $categories[$item['category']] : $categories['sistema'];
		$uid = htmlspecialchars((string)$item['id'], ENT_QUOTES, 'UTF-8');
		$main_content .= '<li>
			<span class="su-date">' . formatServerUpdateDate($item['date']) . '</span>
			<span class="su-badge" style="background:' . htmlspecialchars($cMeta['color'], ENT_QUOTES, 'UTF-8') . ';">' . htmlspecialchars($cMeta['label'], ENT_QUOTES, 'UTF-8') . '</span>
			<a href="#' . $uid . '">' . htmlspecialchars((string)$item['title'], ENT_QUOTES, 'UTF-8') . '</a>
		</li>';
	}
	$main_content .= '</ul></div>';

	foreach ($filteredUpdates as $item) {
		$main_content .= renderServerUpdateCard($item, $categories, array(
			'compact' => false,
			'anchor_id' => true,
		));
	}
} else {
	$main_content .= '<div class="su-card"><p class="su-summary" style="margin:0;">Nenhuma atualiza&ccedil;&atilde;o encontrada para os filtros selecionados. <a href="?subtopic=updates">Limpar filtros</a>.</p></div>';
}

$main_content .= '</div>';
