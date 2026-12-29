<?php
if (!defined('INITIALIZED')) {
	exit;
}

require_once __DIR__ . '/../config/shop_catalog.php';
ensureShopCatalogSeeded($SQL);

$minShopAdminAccess = isset($config['site']['access_shop_admin']) ? (int) $config['site']['access_shop_admin'] : 100;
$isStaffShopAdmin = false;
if ($logged && isset($account_logged)) {
	$accType = 0;
	$accRow = $SQL->query('SELECT `type` FROM `accounts` WHERE `id` = ' . (int) $account_logged->getId() . ' LIMIT 1')->fetch();
	if ($accRow) {
		$accType = (int) $accRow['type'];
	}
	if ($group_id_of_acc_logged >= $minShopAdminAccess || $accType >= 4) {
		$isStaffShopAdmin = true;
	}
}

if (!$isStaffShopAdmin) {
	$main_content .= '
	<div class="TableContainer">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/global/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-vertical.gif);"></span>
				<div class="Text">Acesso Restrito</div>
				<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/global/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<table class="Table1" cellpadding="0" cellspacing="0">
			<tr><td>
				<div class="InnerTableContainer">
					<table style="width:100%;">
						<tr><td style="padding:14px; color:#8b1a1a; font-weight:bold;">Acesso negado. Apenas membros autorizados da Staff podem gerenciar a loja.</td></tr>
					</table>
				</div>
			</td></tr>
		</table>
	</div>';
	return;
}

// Helpers locais do Shop Admin
function shopAdminCategories($config) {
	$cats = array();
	if (isset($config['site']['shop_categories']) && is_array($config['site']['shop_categories'])) {
		foreach ($config['site']['shop_categories'] as $label => $info) {
			$id = isset($info['id']) ? (int) $info['id'] : 0;
			if ($id > 0) {
				$cats[$id] = $label;
			}
		}
	}
	if (empty($cats)) {
		$cats = array(
			1 => 'Items Vips',
			2 => 'Itens',
			3 => 'Utilitarios',
			4 => 'Montarias',
			5 => 'Outfits',
			6 => 'Itens de Quest'
		);
	}
	ksort($cats);
	return $cats;
}

function shopAdminOfferTypes() {
	return array(
		'item' => 'Item',
		'itemvip' => 'Item VIP',
		'container' => 'Container (BP + Item)',
		'mount' => 'Montaria',
		'addon' => 'Outfit / Addon',
		'bless' => 'Blessings'
	);
}

function shopAdminGetServerPath($config) {
	if (isset($config['site']['serverPath']) && $config['site']['serverPath'] !== '') {
		return rtrim((string) $config['site']['serverPath'], "/\\");
	}
	if (isset($config['site']['server_path']) && $config['site']['server_path'] !== '') {
		return rtrim((string) $config['site']['server_path'], "/\\");
	}
	$localFallback = realpath(__DIR__ . '/../../server');
	return $localFallback ? $localFallback : '';
}

function shopAdminLoadItemNames($serverPath) {
	static $cache = null;
	if ($cache !== null) {
		return $cache;
	}
	$cache = array();
	if ($serverPath === '') {
		return $cache;
	}
	$xmlFile = $serverPath . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'items' . DIRECTORY_SEPARATOR . 'items.xml';
	if (!is_readable($xmlFile)) {
		return $cache;
	}
	$xml = @simplexml_load_file($xmlFile);
	if ($xml && isset($xml->item)) {
		foreach ($xml->item as $item) {
			$id = (int) $item['id'];
			if ($id > 0 && isset($item['name'])) {
				$cache[$id] = (string) $item['name'];
			}
		}
	}
	return $cache;
}

function shopAdminLoadMountNames($serverPath) {
	static $cache = null;
	if ($cache !== null) {
		return $cache;
	}
	$cache = array();
	if ($serverPath === '') {
		return $cache;
	}
	$xmlFile = $serverPath . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'XML' . DIRECTORY_SEPARATOR . 'mounts.xml';
	if (!is_readable($xmlFile)) {
		return $cache;
	}
	$xml = @simplexml_load_file($xmlFile);
	if ($xml && isset($xml->mount)) {
		foreach ($xml->mount as $m) {
			$id = (int) $m['id'];
			if ($id > 0 && isset($m['name'])) {
				$cache[$id] = (string) $m['name'];
			}
		}
	}
	return $cache;
}

function shopAdminOfferImage($type, $id) {
	$id = (int) $id;
	if ($type === 'mount') {
		$rel = './images/mounts/' . $id . '.gif';
		$fs = __DIR__ . '/../images/mounts/' . $id . '.gif';
		if (file_exists($fs)) {
			$mt = (int) @filemtime($fs);
			return $mt > 0 ? ($rel . '?v=' . $mt) : $rel;
		}
		return './images/mounts/1.gif';
	}
	if ($type === 'addon' || $type === 'outfit') {
		$rel = './images/addons/' . $id . '.gif';
		$fs = __DIR__ . '/../images/addons/' . $id . '.gif';
		if (file_exists($fs)) {
			$mt = (int) @filemtime($fs);
			return $mt > 0 ? ($rel . '?v=' . $mt) : $rel;
		}
		return './images/addons/130.gif';
	}
	$rel = './images/items/' . $id . '.gif';
	$fs = __DIR__ . '/../images/items/' . $id . '.gif';
	if (file_exists($fs)) {
		$mt = (int) @filemtime($fs);
		return $mt > 0 ? ($rel . '?v=' . $mt) : $rel;
	}
	return './images/items/2160.gif';
}

function shopAdminRenderBoxStart($title, $layout_name) {
	return '
	<div class="TableContainer" style="margin-bottom:14px;">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/global/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-vertical.gif);"></span>
				<div class="Text">' . htmlspecialchars($title) . '</div>
				<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/global/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/global/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<table class="Table3" cellpadding="0" cellspacing="0">
			<tr><td>
				<div class="InnerTableContainer" style="padding:10px;">';
}

function shopAdminRenderBoxEnd() {
	return '
				</div>
			</td></tr>
		</table>
	</div>';
}

$categories = shopAdminCategories($config);
$offerTypes = shopAdminOfferTypes();
$serverPath = shopAdminGetServerPath($config);
$currentAction = isset($action) && $action !== '' ? $action : 'viewoffer';
$feedbackHtml = '';

// === PROCESSAMENTO DE ACOES ===

// 1) Remover oferta
if ($currentAction === 'deleteoffer') {
	$delId = isset($_REQUEST['id']) ? (int) $_REQUEST['id'] : 0;
	if ($delId > 0) {
		$exists = $SQL->query('SELECT `id`, `offer_name` FROM `z_shop_offer` WHERE `id` = ' . $delId . ' LIMIT 1')->fetch();
		if ($exists) {
			$SQL->query('DELETE FROM `z_shop_offer` WHERE `id` = ' . $delId . ' LIMIT 1');
			$feedbackHtml = '<div class="sa-alert sa-alert-success">Oferta <b>#' . $delId . ' (' . htmlspecialchars($exists['offer_name']) . ')</b> removida da loja com sucesso.</div>';
		} else {
			$feedbackHtml = '<div class="sa-alert sa-alert-error">Oferta #' . $delId . ' nao encontrada.</div>';
		}
	}
	$currentAction = 'viewoffer';
}

// 2) Salvar nova oferta
if ($currentAction === 'addoffer' && $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_offer'])) {
	$shop_points = isset($_POST['shop_points']) ? (int) $_POST['shop_points'] : 0;
	$shop_offer_type = isset($_POST['offer_type']) ? trim((string) $_POST['offer_type']) : 'item';
	if (!array_key_exists($shop_offer_type, $offerTypes)) {
		$shop_offer_type = 'item';
	}
	$shop_itemid1 = isset($_POST['shop_itemid1']) ? max(0, (int) $_POST['shop_itemid1']) : 0;
	$shop_count1 = isset($_POST['shop_count1']) ? max(0, (int) $_POST['shop_count1']) : 1;
	$shop_itemid2 = isset($_POST['shop_itemid2']) ? max(0, (int) $_POST['shop_itemid2']) : 0;
	$shop_count2 = isset($_POST['shop_count2']) ? max(0, (int) $_POST['shop_count2']) : 0;
	$shop_offer_category = isset($_POST['shop_offer_category']) ? (int) $_POST['shop_offer_category'] : 1;
	if (!array_key_exists($shop_offer_category, $categories)) {
		$shop_offer_category = 1;
	}
	$shop_offer_name = isset($_POST['shop_offer_name']) ? trim((string) $_POST['shop_offer_name']) : '';
	$shop_offer_description = isset($_POST['shop_offer_description']) ? trim((string) $_POST['shop_offer_description']) : '';
	$shop_offer_new = isset($_POST['shop_offer_new']) ? 1 : 0;

	if ($shop_points <= 0 || $shop_offer_name === '') {
		$feedbackHtml = '<div class="sa-alert sa-alert-error">Preencha o <b>Nome da Oferta</b> e um valor de <b>TP$ (Pontos)</b> maior que zero.</div>';
	} else {
		$SQL->query(
			'INSERT INTO `z_shop_offer` (`points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new`, `pid`) VALUES ('
			. $shop_points . ', '
			. $shop_itemid1 . ', '
			. $shop_count1 . ', '
			. $shop_itemid2 . ', '
			. $shop_count2 . ', '
			. $SQL->quote($shop_offer_type) . ', '
			. $SQL->quote($shop_offer_description) . ', '
			. $SQL->quote($shop_offer_name) . ', '
			. $shop_offer_category . ', '
			. $shop_offer_new . ', 0)'
		);
		$feedbackHtml = '<div class="sa-alert sa-alert-success">Oferta <b>' . htmlspecialchars($shop_offer_name) . '</b> adicionada na categoria <b>' . htmlspecialchars($categories[$shop_offer_category]) . '</b> por <b>' . $shop_points . ' TP$</b>!</div>';
		$currentAction = 'viewoffer';
	}
}

// 3) Salvar edicao de oferta
if ($currentAction === 'edited' && $_SERVER['REQUEST_METHOD'] === 'POST') {
	$editId = isset($_REQUEST['id']) ? (int) $_REQUEST['id'] : 0;
	$shop_points = isset($_POST['shop_points']) ? (int) $_POST['shop_points'] : 0;
	$shop_offer_type = isset($_POST['offer_type']) ? trim((string) $_POST['offer_type']) : 'item';
	if (!array_key_exists($shop_offer_type, $offerTypes)) {
		$shop_offer_type = 'item';
	}
	$shop_itemid1 = isset($_POST['shop_itemid1']) ? max(0, (int) $_POST['shop_itemid1']) : 0;
	$shop_count1 = isset($_POST['shop_count1']) ? max(0, (int) $_POST['shop_count1']) : 1;
	$shop_itemid2 = isset($_POST['shop_itemid2']) ? max(0, (int) $_POST['shop_itemid2']) : 0;
	$shop_count2 = isset($_POST['shop_count2']) ? max(0, (int) $_POST['shop_count2']) : 0;
	$shop_offer_category = isset($_POST['shop_offer_category']) ? (int) $_POST['shop_offer_category'] : 1;
	if (!array_key_exists($shop_offer_category, $categories)) {
		$shop_offer_category = 1;
	}
	$shop_offer_name = isset($_POST['shop_offer_name']) ? trim((string) $_POST['shop_offer_name']) : '';
	$shop_offer_description = isset($_POST['shop_offer_description']) ? trim((string) $_POST['shop_offer_description']) : '';
	$shop_offer_new = isset($_POST['shop_offer_new']) ? 1 : 0;

	if ($editId <= 0 || $shop_points <= 0 || $shop_offer_name === '') {
		$feedbackHtml = '<div class="sa-alert sa-alert-error">Dados invalidos para edicao. Verifique o nome e os pontos (TP$).</div>';
		$currentAction = 'editoffer';
	} else {
		$SQL->query(
			'UPDATE `z_shop_offer` SET '
			. '`points` = ' . $shop_points . ', '
			. '`itemid1` = ' . $shop_itemid1 . ', '
			. '`count1` = ' . $shop_count1 . ', '
			. '`itemid2` = ' . $shop_itemid2 . ', '
			. '`count2` = ' . $shop_count2 . ', '
			. '`offer_type` = ' . $SQL->quote($shop_offer_type) . ', '
			. '`offer_description` = ' . $SQL->quote($shop_offer_description) . ', '
			. '`offer_name` = ' . $SQL->quote($shop_offer_name) . ', '
			. '`offer_category` = ' . $shop_offer_category . ', '
			. '`offer_new` = ' . $shop_offer_new
			. ' WHERE `id` = ' . $editId . ' LIMIT 1'
		);
		$feedbackHtml = '<div class="sa-alert sa-alert-success">Oferta <b>#' . $editId . ' (' . htmlspecialchars($shop_offer_name) . ')</b> atualizada com sucesso!</div>';
		$currentAction = 'viewoffer';
	}
}

// 4) Adicionar pontos para player
if ($currentAction === 'points' && $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_points'])) {
	$charName = isset($_POST['character']) ? trim((string) $_POST['character']) : '';
	$pointsAmt = isset($_POST['points']) ? (int) $_POST['points'] : 0;
	if ($charName === '' || $pointsAmt === 0) {
		$feedbackHtml = '<div class="sa-alert sa-alert-error">Informe o nome do personagem e uma quantidade de TP$ diferente de zero.</div>';
	} else {
		$player_data = $SQL->query('SELECT `id`, `name`, `account_id` FROM `players` WHERE `name` = ' . $SQL->quote($charName) . ' LIMIT 1')->fetch();
		if (!$player_data) {
			$feedbackHtml = '<div class="sa-alert sa-alert-error">Personagem <b>' . htmlspecialchars($charName) . '</b> nao encontrado.</div>';
		} else {
			$accId = (int) $player_data['account_id'];
			$SQL->query('UPDATE `accounts` SET `premium_points` = GREATEST(0, `premium_points` + ' . $pointsAmt . '), `backup_points` = GREATEST(0, `backup_points` + ' . $pointsAmt . ') WHERE `id` = ' . $accId);
			$accRow = $SQL->query('SELECT `premium_points` FROM `accounts` WHERE `id` = ' . $accId . ' LIMIT 1')->fetch();
			$newBal = $accRow ? (int) $accRow['premium_points'] : 0;
			$feedbackHtml = '<div class="sa-alert sa-alert-success"><b>' . $pointsAmt . ' TP$</b> aplicados na conta do personagem <b>' . htmlspecialchars($player_data['name']) . '</b>. Saldo atual: <b>' . $newBal . ' TP$</b>.</div>';
		}
	}
}

// === ESTILOS ===
$main_content .= '
<style>
.sa-wrap { font-family: Verdana, Arial, sans-serif; font-size: 12px; color: #5A2800; }
.sa-nav { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: space-between; background: #f1e0c6; border: 1px solid #a8875a; padding: 10px 12px; border-radius: 4px; margin-bottom: 12px; }
.sa-nav-links { display: flex; flex-wrap: wrap; gap: 8px; }
.sa-btn { display: inline-flex; align-items: center; gap: 6px; padding: 7px 14px; border-radius: 3px; font-weight: bold; font-size: 11px; text-decoration: none !important; cursor: pointer; border: 1px solid #6b431c; background: linear-gradient(180deg, #f8e9cb 0%, #dfc08f 100%); color: #4b2400 !important; box-shadow: inset 0 1px 0 rgba(255,255,255,0.6); }
.sa-btn:hover { background: linear-gradient(180deg, #fff3dc 0%, #e7cb9d 100%); }
.sa-btn.active, .sa-btn-primary { background: linear-gradient(180deg, #2d7a36 0%, #1c5323 100%); border-color: #133b18; color: #fff !important; text-shadow: 0 1px 1px rgba(0,0,0,0.4); }
.sa-btn-primary:hover { background: linear-gradient(180deg, #358f3f 0%, #22632b 100%); }
.sa-btn-danger { background: linear-gradient(180deg, #b83b3b 0%, #862222 100%); border-color: #5e1414; color: #fff !important; }
.sa-btn-danger:hover { background: linear-gradient(180deg, #cf4646 0%, #9b2929 100%); }
.sa-btn-sm { padding: 4px 9px; font-size: 11px; }
.sa-alert { padding: 10px 14px; border-radius: 4px; margin-bottom: 12px; font-size: 12px; border: 1px solid; }
.sa-alert-success { background: #e6f5e8; border-color: #3c8c47; color: #1d5725; }
.sa-alert-error { background: #fbe8e8; border-color: #b53b3b; color: #7a1818; }
.sa-filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; justify-content: space-between; margin-bottom: 12px; padding: 10px; background: #f5ebd9; border: 1px solid #cbb187; border-radius: 4px; }
.sa-cat-pills { display: flex; flex-wrap: wrap; gap: 6px; }
.sa-pill { padding: 5px 10px; border-radius: 14px; font-size: 11px; font-weight: bold; text-decoration: none !important; background: #e6d1ae; color: #5A2800 !important; border: 1px solid #b89866; }
.sa-pill.active { background: #5A2800; color: #fff !important; border-color: #3a1800; }
.sa-search { padding: 6px 10px; border: 1px solid #a8875a; border-radius: 3px; background: #fffdf8; color: #3d1c00; min-width: 220px; font-size: 12px; }
.sa-table { width: 100%; border-collapse: collapse; background: #f9f0e0; }
.sa-table th { background: #505050; color: #fff; font-size: 11px; text-align: left; padding: 8px 8px; border: 1px solid #3c3c3c; }
.sa-table td { padding: 7px 8px; border: 1px solid #d4be98; vertical-align: middle; font-size: 11px; }
.sa-table tr:nth-child(even) td { background: #f1e2c8; }
.sa-table tr:hover td { background: #faeed8; }
.sa-sprite-box { width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; background: #e7d5b5; border: 1px solid #b99968; border-radius: 4px; margin: 0 auto; }
.sa-sprite-box img { max-width: 44px; max-height: 44px; image-rendering: pixelated; }
.sa-badge { display: inline-block; padding: 2px 7px; border-radius: 10px; font-size: 10px; font-weight: bold; }
.sa-badge-type { background: #e2cfa9; color: #4b2400; border: 1px solid #b99968; }
.sa-badge-new { background: #2d7a36; color: #fff; }
.sa-form-grid { display: grid; grid-template-columns: 1fr 220px; gap: 16px; align-items: start; }
@media (max-width: 720px) { .sa-form-grid { grid-template-columns: 1fr; } }
.sa-form-table { width: 100%; border-collapse: collapse; }
.sa-form-table td { padding: 7px 8px; border-bottom: 1px solid #e2cfa9; vertical-align: middle; }
.sa-form-table td.sa-label { width: 170px; font-weight: bold; color: #4b2400; }
.sa-input, .sa-select, .sa-textarea { width: 100%; box-sizing: border-box; padding: 6px 8px; border: 1px solid #a8875a; border-radius: 3px; background: #fffdf8; color: #3d1c00; font-family: Verdana, Arial, sans-serif; font-size: 12px; }
.sa-preview-card { background: #f1e0c6; border: 1px solid #a8875a; border-radius: 4px; padding: 14px; text-align: center; }
.sa-preview-img { width: 80px; height: 80px; margin: 10px auto; display: flex; align-items: center; justify-content: center; background: #e7d5b5; border: 1px solid #b99968; border-radius: 6px; }
.sa-preview-img img { max-width: 68px; max-height: 68px; image-rendering: pixelated; }
.sa-hint { font-size: 10px; color: #7a5228; margin-top: 3px; }
</style>
<div class="sa-wrap">';

// Navegacao superior
$totalOffersRow = $SQL->query('SELECT COUNT(*) AS total FROM `z_shop_offer`')->fetch();
$totalOffers = $totalOffersRow ? (int) $totalOffersRow['total'] : 0;

$main_content .= '
<div class="sa-nav">
	<div class="sa-nav-links">
		<a href="?subtopic=shopadmin&action=viewoffer" class="sa-btn ' . ($currentAction === 'viewoffer' ? 'active' : '') . '">Gerenciar Ofertas (' . $totalOffers . ')</a>
		<a href="?subtopic=shopadmin&action=addoffer" class="sa-btn ' . ($currentAction === 'addoffer' ? 'active' : '') . '">+ Adicionar Oferta</a>
		<a href="?subtopic=shopadmin&action=points" class="sa-btn ' . ($currentAction === 'points' ? 'active' : '') . '">Adicionar TP$ (Pontos)</a>
	</div>
	<div>
		<a href="?subtopic=shopsystem" class="sa-btn">Abrir Loja do Site &rarr;</a>
	</div>
</div>';

$main_content .= $feedbackHtml;

// === VIEW 1: ADICIONAR / EDITAR OFERTA ===
if ($currentAction === 'addoffer' || $currentAction === 'editoffer') {
	$isEdit = ($currentAction === 'editoffer');
	$editId = $isEdit ? (isset($_REQUEST['id']) ? (int) $_REQUEST['id'] : 0) : 0;
	$formData = array(
		'points' => 500,
		'itemid1' => 2160,
		'count1' => 1,
		'itemid2' => 0,
		'count2' => 0,
		'offer_type' => 'item',
		'offer_category' => 1,
		'offer_name' => '',
		'offer_description' => '',
		'offer_new' => 0
	);

	if ($isEdit) {
		$row = $SQL->query('SELECT * FROM `z_shop_offer` WHERE `id` = ' . $editId . ' LIMIT 1')->fetch();
		if (!$row) {
			$main_content .= '<div class="sa-alert sa-alert-error">Oferta #' . $editId . ' nao encontrada para edicao.</div>';
			$currentAction = 'viewoffer';
		} else {
			$formData = $row;
		}
	}

	if ($currentAction === 'addoffer' || $currentAction === 'editoffer') {
		$formAction = $isEdit
			? '?subtopic=shopadmin&action=edited&id=' . $editId
			: '?subtopic=shopadmin&action=addoffer';
		$boxTitle = $isEdit ? ('Editar Oferta #' . $editId) : 'Adicionar Nova Oferta na Loja';
		$previewSrc = shopAdminOfferImage($formData['offer_type'], $formData['itemid1']);

		$main_content .= shopAdminRenderBoxStart($boxTitle, $layout_name);
		$main_content .= '
		<form action="' . $formAction . '" method="post">
			<input type="hidden" name="save_offer" value="1">
			<div class="sa-form-grid">
				<div>
					<table class="sa-form-table">
						<tr>
							<td class="sa-label">Tipo de Oferta:</td>
							<td>
								<select name="offer_type" id="sa_offer_type" class="sa-select" onchange="saUpdateFields()">';
		foreach ($offerTypes as $tKey => $tLabel) {
			$sel = ($formData['offer_type'] === $tKey) ? ' selected' : '';
			$main_content .= '<option value="' . htmlspecialchars($tKey) . '"' . $sel . '>' . htmlspecialchars($tLabel) . '</option>';
		}
		$main_content .= '
								</select>
							</td>
						</tr>
						<tr>
							<td class="sa-label">Categoria da Loja:</td>
							<td>
								<select name="shop_offer_category" id="sa_offer_category" class="sa-select">';
		foreach ($categories as $cId => $cLabel) {
			$sel = ((int) $formData['offer_category'] === (int) $cId) ? ' selected' : '';
			$main_content .= '<option value="' . (int) $cId . '"' . $sel . '>' . (int) $cId . ' - ' . htmlspecialchars($cLabel) . '</option>';
		}
		$main_content .= '
								</select>
							</td>
						</tr>
						<tr>
							<td class="sa-label">Nome na Loja:</td>
							<td><input type="text" name="shop_offer_name" maxlength="64" class="sa-input" value="' . htmlspecialchars($formData['offer_name']) . '" required placeholder="Ex: Magic Plate Armor"></td>
						</tr>
						<tr>
							<td class="sa-label">Preco (TP$):</td>
							<td><input type="number" name="shop_points" min="1" max="999999" class="sa-input" style="max-width:160px;" value="' . (int) $formData['points'] . '" required></td>
						</tr>
						<tr>
							<td class="sa-label" id="sa_lbl_id1">Item ID:</td>
							<td>
								<input type="number" name="shop_itemid1" id="sa_itemid1" min="0" class="sa-input" style="max-width:160px;" value="' . (int) $formData['itemid1'] . '" oninput="saUpdatePreview()">
								<div class="sa-hint" id="sa_hint_id1">ID do item no items.xml (ou Mount ID / LookType Masculino).</div>
							</td>
						</tr>
						<tr>
							<td class="sa-label" id="sa_lbl_count1">Quantidade:</td>
							<td>
								<input type="number" name="shop_count1" id="sa_count1" min="0" class="sa-input" style="max-width:160px;" value="' . (int) $formData['count1'] . '">
								<div class="sa-hint" id="sa_hint_count1">Para Outfits, informe aqui o LookType Feminino.</div>
							</td>
						</tr>
						<tr id="sa_row_id2">
							<td class="sa-label">Item ID (no Container):</td>
							<td><input type="number" name="shop_itemid2" min="0" class="sa-input" style="max-width:160px;" value="' . (int) $formData['itemid2'] . '"></td>
						</tr>
						<tr id="sa_row_count2">
							<td class="sa-label">Qtd Item (no Container):</td>
							<td><input type="number" name="shop_count2" min="0" class="sa-input" style="max-width:160px;" value="' . (int) $formData['count2'] . '"></td>
						</tr>
						<tr>
							<td class="sa-label">Descricao:</td>
							<td><textarea name="shop_offer_description" rows="3" class="sa-textarea" placeholder="Descricao exibida no tooltip da loja...">' . htmlspecialchars($formData['offer_description']) . '</textarea></td>
						</tr>
						<tr>
							<td class="sa-label">Destaque:</td>
							<td><label style="cursor:pointer;"><input type="checkbox" name="shop_offer_new" value="1" ' . (!empty($formData['offer_new']) ? 'checked' : '') . '> Exibir selo <b>NEW</b> no card da loja</label></td>
						</tr>
					</table>
					<div style="margin-top:12px; display:flex; gap:8px;">
						<button type="submit" class="sa-btn sa-btn-primary">' . ($isEdit ? 'Salvar Alteracoes' : 'Adicionar na Loja') . '</button>
						<a href="?subtopic=shopadmin&action=viewoffer" class="sa-btn">Cancelar</a>
					</div>
				</div>
				<div class="sa-preview-card">
					<div style="font-weight:bold; margin-bottom:4px;">Preview da Sprite</div>
					<div class="sa-preview-img"><img id="sa_preview_img" src="' . htmlspecialchars($previewSrc) . '" alt="Sprite"></div>
					<div class="sa-hint" id="sa_preview_path">' . htmlspecialchars($previewSrc) . '</div>
				</div>
			</div>
		</form>
		<script type="text/javascript">
		function saUpdateFields() {
			var t = document.getElementById("sa_offer_type").value;
			var lbl1 = document.getElementById("sa_lbl_id1");
			var hint1 = document.getElementById("sa_hint_id1");
			var lblc1 = document.getElementById("sa_lbl_count1");
			var hintc1 = document.getElementById("sa_hint_count1");
			var r2 = document.getElementById("sa_row_id2");
			var rc2 = document.getElementById("sa_row_count2");

			r2.style.display = (t === "container") ? "" : "none";
			rc2.style.display = (t === "container") ? "" : "none";

			if (t === "mount") {
				lbl1.textContent = "Mount ID:";
				hint1.textContent = "ID da montaria em server/data/XML/mounts.xml.";
				lblc1.textContent = "Quantidade:";
				hintc1.textContent = "Padrao: 1";
			} else if (t === "addon") {
				lbl1.textContent = "LookType Masculino:";
				hint1.textContent = "lookType masculino em outfits.xml (usado tambem na sprite).";
				lblc1.textContent = "LookType Feminino:";
				hintc1.textContent = "lookType feminino em outfits.xml.";
			} else if (t === "container") {
				lbl1.textContent = "Container ID:";
				hint1.textContent = "ID da backpack/bag em items.xml.";
				lblc1.textContent = "Qtd Container:";
				hintc1.textContent = "Padrao: 1";
			} else {
				lbl1.textContent = "Item ID:";
				hint1.textContent = "ID do item em server/data/items/items.xml.";
				lblc1.textContent = "Quantidade:";
				hintc1.textContent = "Quantidade entregue ao jogador.";
			}
			saUpdatePreview();
		}
		function saUpdatePreview() {
			var t = document.getElementById("sa_offer_type").value;
			var id = parseInt(document.getElementById("sa_itemid1").value || "0", 10);
			if (isNaN(id) || id < 0) id = 0;
			var verSuffix = "?v=' . (int)time() . '";
			var url = "./images/items/" + id + ".gif" + verSuffix;
			if (t === "mount") url = "./images/mounts/" + id + ".gif" + verSuffix;
			else if (t === "addon") url = "./images/addons/" + id + ".gif" + verSuffix;
			var img = document.getElementById("sa_preview_img");
			img.onerror = function() {
				this.onerror = null;
				if (t === "mount") this.src = "./images/mounts/1.gif";
				else if (t === "addon") this.src = "./images/addons/130.gif";
				else this.src = "./images/items/2160.gif";
			};
			img.src = url;
			document.getElementById("sa_preview_path").textContent = url;
		}
		saUpdateFields();
		</script>';
		$main_content .= shopAdminRenderBoxEnd();
	}
}

// === VIEW 2: ADICIONAR PONTOS ===
elseif ($currentAction === 'points') {
	$main_content .= shopAdminRenderBoxStart('Adicionar Tibia Points (TP$) para Jogador', $layout_name);
	$main_content .= '
	<form action="?subtopic=shopadmin&action=points" method="post">
		<input type="hidden" name="save_points" value="1">
		<table class="sa-form-table" style="max-width:520px;">
			<tr>
				<td class="sa-label">Nome do Personagem:</td>
				<td><input type="text" name="character" class="sa-input" required placeholder="Ex: Admin"></td>
			</tr>
			<tr>
				<td class="sa-label">Quantidade de TP$:</td>
				<td>
					<input type="number" name="points" class="sa-input" style="max-width:160px;" required placeholder="Ex: 1000">
					<div class="sa-hint">Use valor negativo para remover pontos se necessario.</div>
				</td>
			</tr>
		</table>
		<div style="margin-top:12px;">
			<button type="submit" class="sa-btn sa-btn-primary">Aplicar Pontos</button>
		</div>
	</form>';
	$main_content .= shopAdminRenderBoxEnd();
}

// === VIEW 3: LISTAR / GERENCIAR OFERTAS ===
if ($currentAction === 'viewoffer') {
	$filterCat = isset($_GET['cat']) ? (int) $_GET['cat'] : 0;
	$searchQuery = isset($_GET['q']) ? trim((string) $_GET['q']) : '';

	$itemNames = shopAdminLoadItemNames($serverPath);
	$mountNames = shopAdminLoadMountNames($serverPath);

	$whereParts = array();
	if ($filterCat > 0 && array_key_exists($filterCat, $categories)) {
		$whereParts[] = '`offer_category` = ' . $filterCat;
	}
	if ($searchQuery !== '') {
		$qLike = $SQL->quote('%' . $searchQuery . '%');
		$qInt = (int) $searchQuery;
		$whereParts[] = '(`offer_name` LIKE ' . $qLike . ' OR `offer_description` LIKE ' . $qLike . ($qInt > 0 ? ' OR `itemid1` = ' . $qInt . ' OR `id` = ' . $qInt : '') . ')';
	}
	$whereSql = !empty($whereParts) ? (' WHERE ' . implode(' AND ', $whereParts)) : '';

	$offers = $SQL->query('SELECT `id`, `points`, `itemid1`, `count1`, `itemid2`, `count2`, `offer_type`, `offer_description`, `offer_name`, `offer_category`, `offer_new` FROM `z_shop_offer`' . $whereSql . ' ORDER BY `offer_category` ASC, `id` ASC');

	$main_content .= shopAdminRenderBoxStart('Ofertas Cadastradas na Loja', $layout_name);
	$main_content .= '
	<div class="sa-filters">
		<div class="sa-cat-pills">
			<a href="?subtopic=shopadmin&action=viewoffer" class="sa-pill ' . ($filterCat === 0 ? 'active' : '') . '">Todas</a>';
	foreach ($categories as $cId => $cLabel) {
		$activeCls = ($filterCat === (int) $cId) ? 'active' : '';
		$main_content .= '<a href="?subtopic=shopadmin&action=viewoffer&cat=' . (int) $cId . ($searchQuery !== '' ? '&q=' . urlencode($searchQuery) : '') . '" class="sa-pill ' . $activeCls . '">' . htmlspecialchars($cLabel) . '</a>';
	}
	$main_content .= '
		</div>
		<form action="" method="get" style="display:flex; gap:6px; align-items:center;">
			<input type="hidden" name="subtopic" value="shopadmin">
			<input type="hidden" name="action" value="viewoffer">';
	if ($filterCat > 0) {
		$main_content .= '<input type="hidden" name="cat" value="' . $filterCat . '">';
	}
	$main_content .= '
			<input type="text" name="q" class="sa-search" value="' . htmlspecialchars($searchQuery) . '" placeholder="Buscar nome ou ID...">
			<button type="submit" class="sa-btn">Buscar</button>
		</form>
	</div>

	<div style="overflow-x:auto;">
		<table class="sa-table">
			<thead>
				<tr>
					<th style="width:42px;">ID</th>
					<th style="width:58px; text-align:center;">Sprite</th>
					<th>Oferta</th>
					<th style="width:110px;">Categoria</th>
					<th style="width:90px;">Tipo</th>
					<th style="width:130px;">ID / Qtd</th>
					<th style="width:75px;">Preco</th>
					<th style="width:140px; text-align:center;">Acoes</th>
				</tr>
			</thead>
			<tbody>';

	$rowCount = 0;
	if ($offers) {
		foreach ($offers as $shop) {
			$rowCount++;
			$oid = (int) $shop['id'];
			$type = (string) $shop['offer_type'];
			$id1 = (int) $shop['itemid1'];
			$c1 = (int) $shop['count1'];
			$catId = (int) $shop['offer_category'];
			$catLabel = isset($categories[$catId]) ? $categories[$catId] : ('Cat #' . $catId);
			$typeLabel = isset($offerTypes[$type]) ? $offerTypes[$type] : $type;
			$sprite = shopAdminOfferImage($type, $id1);

			$refName = '';
			if ($type === 'mount' && isset($mountNames[$id1])) {
				$refName = $mountNames[$id1];
			} elseif ($type !== 'mount' && $type !== 'addon' && $type !== 'outfit' && isset($itemNames[$id1])) {
				$refName = $itemNames[$id1];
			}

			$idInfo = '<b>' . $id1 . '</b>';
			if ($type === 'addon' || $type === 'outfit') {
				$idInfo = 'M: <b>' . $id1 . '</b> / F: <b>' . $c1 . '</b>';
			} else {
				$idInfo .= ' &times; ' . $c1;
				if ($refName !== '') {
					$idInfo .= '<div class="sa-hint">' . htmlspecialchars($refName) . '</div>';
				}
			}

			$main_content .= '
				<tr>
					<td>#' . $oid . '</td>
					<td><div class="sa-sprite-box"><img src="' . htmlspecialchars($sprite) . '" alt=""></div></td>
					<td>
						<b>' . htmlspecialchars($shop['offer_name']) . '</b>'
						. (!empty($shop['offer_new']) ? ' <span class="sa-badge sa-badge-new">NEW</span>' : '') . '
						<div class="sa-hint">' . htmlspecialchars($shop['offer_description']) . '</div>
					</td>
					<td>' . htmlspecialchars($catLabel) . '</td>
					<td><span class="sa-badge sa-badge-type">' . htmlspecialchars($typeLabel) . '</span></td>
					<td>' . $idInfo . '</td>
					<td><b>' . (int) $shop['points'] . '</b> TP$</td>
					<td style="text-align:center; white-space:nowrap;">
						<a href="?subtopic=shopadmin&action=editoffer&id=' . $oid . '" class="sa-btn sa-btn-sm">Editar</a>
						<a href="?subtopic=shopadmin&action=deleteoffer&id=' . $oid . '" class="sa-btn sa-btn-danger sa-btn-sm" onclick="return confirm(\'Tem certeza que deseja remover a oferta #' . $oid . ' (' . htmlspecialchars(addslashes($shop['offer_name'])) . ') da loja?\');">Remover</a>
					</td>
				</tr>';
		}
	}

	if ($rowCount === 0) {
		$main_content .= '<tr><td colspan="8" style="text-align:center; padding:18px;">Nenhuma oferta encontrada com os filtros atuais.</td></tr>';
	}

	$main_content .= '
			</tbody>
		</table>
	</div>';
	$main_content .= shopAdminRenderBoxEnd();
}

$main_content .= '</div>';
