<?php
if(!defined('INITIALIZED'))
	exit;

if(!$admin_panel->canAccessModule('item_search'))
{
	header('HTTP/1.1 403 Forbidden');
	exit;
}

$item_server_path = isset($config['site']['serverPath'])
	? (string)$config['site']['serverPath']
	: (string)Website::getWebsiteConfig()->getValue('serverPath');
$item_xml_path = rtrim($item_server_path, '/\\') . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'items' . DIRECTORY_SEPARATOR . 'items.xml';

function adminItemSearchText($value)
{
	$value = (string)$value;
	if(function_exists('mb_check_encoding') && mb_check_encoding($value, 'UTF-8'))
		return $value;
	if(function_exists('iconv'))
	{
		$converted = iconv('ISO-8859-1', 'UTF-8//TRANSLIT', $value);
		if($converted !== false)
			return $converted;
	}
	return $value;
}

function adminItemSearchLoadIndex($path)
{
	$mtime = is_file($path) ? filemtime($path) : 0;
	$cache_key = sha1($path . ':' . $mtime);
	$cache_path = rtrim(sys_get_temp_dir(), '/\\') . DIRECTORY_SEPARATOR . 'otserv_item_index_' . $cache_key . '.json';

	if(is_file($cache_path))
	{
		$cached = @json_decode(@file_get_contents($cache_path), true);
		if(is_array($cached))
			return $cached;
	}

	if(!is_file($path))
		return array();

	libxml_use_internal_errors(true);
	$xml = simplexml_load_file($path);
	if(!$xml)
		return array();

	$index = array();
	foreach($xml->item as $item)
	{
		$name = adminItemSearchText((string)$item['name']);
		if($name === '')
			continue;

		$article = trim(adminItemSearchText((string)$item['article']));
		$attributes = array();
		foreach($item->attribute as $attribute)
		{
			$key = trim((string)$attribute['key']);
			$value = trim(adminItemSearchText((string)$attribute['value']));
			if($key !== '' && $value !== '')
				$attributes[$key] = $value;
		}

		$id = isset($item['id']) ? (int)$item['id'] : 0;
		$from_id = isset($item['fromid']) ? (int)$item['fromid'] : 0;
		$to_id = isset($item['toid']) ? (int)$item['toid'] : 0;
		$ids = array();

		if($id > 0)
		{
			$ids[] = $id;
		}
		elseif($from_id > 0 && $to_id >= $from_id)
		{
			for($range_id = $from_id; $range_id <= $to_id; $range_id++)
				$ids[] = $range_id;
		}

		foreach($ids as $item_id)
		{
			$index[$item_id] = array(
				'id' => $item_id,
				'name' => $name,
				'article' => $article,
				'attributes' => $attributes
			);
		}
	}

	ksort($index);
	$index = array_values($index);
	@file_put_contents($cache_path, json_encode($index, JSON_UNESCAPED_UNICODE));
	return $index;
}

if(isset($_GET['item_search_ajax']))
{
	header('Content-Type: application/json; charset=utf-8');
	header('Cache-Control: no-store');

	$query = isset($_GET['q']) ? trim((string)$_GET['q']) : '';
	$query = function_exists('mb_substr') ? mb_substr($query, 0, 100) : substr($query, 0, 100);

	if($query === '')
	{
		echo json_encode(array('items' => array()), JSON_UNESCAPED_UNICODE);
		exit;
	}

	$index = adminItemSearchLoadIndex($item_xml_path);
	$needle = function_exists('mb_strtolower') ? mb_strtolower($query, 'UTF-8') : strtolower($query);
	$matches = array();

	foreach($index as $item)
	{
		$name_lower = function_exists('mb_strtolower') ? mb_strtolower($item['name'], 'UTF-8') : strtolower($item['name']);
		$id_match = ctype_digit($query) && (string)$item['id'] === $query;
		$id_contains = ctype_digit($query) && strpos((string)$item['id'], $query) !== false;
		$name_match = strpos($name_lower, $needle) !== false;

		if($id_match || $id_contains || $name_match)
		{
			$rank = $id_match ? 0 : ($name_lower === $needle ? 1 : (strpos($name_lower, $needle) === 0 ? 2 : 3));
			$matches[] = array(
				'rank' => $rank,
				'item' => $item
			);
		}

		if(count($matches) >= 300)
			break;
	}

	usort($matches, function($a, $b)
	{
		if($a['rank'] !== $b['rank'])
			return $a['rank'] - $b['rank'];
		return strnatcasecmp($a['item']['name'], $b['item']['name']);
	});

	$result = array();
	foreach(array_slice($matches, 0, 50) as $match)
		$result[] = $match['item'];

	echo json_encode(array('items' => $result), JSON_UNESCAPED_UNICODE);
	exit;
}

$item_image_url = isset($config['site']['item_images_url']) ? (string)$config['site']['item_images_url'] : '/images/items/';
$item_image_extension = isset($config['site']['item_images_extension']) ? (string)$config['site']['item_images_extension'] : '.gif';

$main_content .= '<div class="admin-container item-search-container">
	<div class="admin-header">
		<h1>Pesquisar Itens</h1>
		<p class="subtitle">Consulta em tempo real dos itens disponíveis no servidor</p>
	</div>
	<div class="admin-content">
		<div class="item-search-toolbar">
			<label for="item-search-input">Nome ou ID do item</label>
			<div class="item-search-input-wrap">
				<input id="item-search-input" type="search" autocomplete="off" placeholder="Digite o nome ou o ID..." class="form-control" data-item-search-url="?subtopic=adminpanel&amp;admin_module=item_search&amp;item_search_ajax=1" data-item-image-url="' . htmlspecialchars($item_image_url) . '" data-item-image-extension="' . htmlspecialchars($item_image_extension) . '">
				<span id="item-search-status" class="item-search-status" aria-live="polite"></span>
			</div>
		</div>
		<div id="item-search-empty" class="item-search-empty">Digite pelo menos uma letra ou um ID para pesquisar.</div>
		<div id="item-search-results" class="item-search-results" aria-live="polite"></div>
	</div>
</div>';
?>
