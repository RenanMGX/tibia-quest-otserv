<?php
if(!defined('INITIALIZED'))
	exit;

$search = isset($_GET['filter_character_name']) ? trim((string)$_GET['filter_character_name']) : '';
$page = isset($_GET['page']) && is_numeric($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$per_page = 20;
$offset = ($page - 1) * $per_page;
$search_safe = $SQL->quote('%' . $search . '%');

try
{
	$where = '';
	if($search !== '')
		$where = ' WHERE p.name LIKE ' . $search_safe;

	$total_row = $SQL->query('SELECT COUNT(*) AS total FROM players p' . $where)->fetch();
	$total = $total_row ? (int)$total_row['total'] : 0;
	$total_pages = max(1, (int)ceil($total / $per_page));

	$characters = $SQL->query(
		'SELECT p.id, p.name, p.level, p.vocation, p.town_id, p.lastlogin, a.name AS account_name, a.type AS account_type,
		 EXISTS(SELECT 1 FROM players_online po WHERE po.player_id = p.id) AS online_status
		 FROM players p
		 JOIN accounts a ON a.id = p.account_id' . $where . '
		 ORDER BY p.level DESC, p.name ASC
		 LIMIT ' . (int)$offset . ', ' . (int)$per_page
	)->fetchAll();

	$total_accounts = $SQL->query('SELECT COUNT(*) AS total FROM accounts')->fetch();
	$online_count = $SQL->query('SELECT COUNT(*) AS total FROM players_online')->fetch();
}
catch(PDOException $e)
{
	$characters = array();
	$total = 0;
	$total_pages = 1;
	$total_accounts = array('total' => 0);
	$online_count = array('total' => 0);
	$error = 'Erro ao carregar personagens: ' . $e->getMessage();
}

$vocations = array(0 => 'Sem vocação', 1 => 'Sorcerer', 2 => 'Druid', 3 => 'Paladin', 4 => 'Knight');

$main_content .= '<div class="admin-container">
	<div class="admin-header"><h1>Gerenciar Personagens</h1><p class="subtitle">Consulta e acompanhamento dos personagens registrados</p></div>
	<div class="admin-content">
		<div class="stats-overview">
			<div class="stat-card"><div class="stat-icon">⚔️</div><div class="stat-info"><h3>Personagens</h3><p class="stat-value">' . $total . '</p></div></div>
			<div class="stat-card"><div class="stat-icon">👥</div><div class="stat-info"><h3>Contas</h3><p class="stat-value">' . (int)$total_accounts['total'] . '</p></div></div>
			<div class="stat-card"><div class="stat-icon">ON</div><div class="stat-info"><h3>Online agora</h3><p class="stat-value">' . (int)$online_count['total'] . '</p></div></div>
		</div>

		<div class="table-section">
			<h2>Personagens</h2>
			<form method="GET" class="filter-form">
				<input type="hidden" name="subtopic" value="adminpanel">
				<input type="hidden" name="admin_module" value="character_management">
				<div class="search-box">
					<input type="text" name="filter_character_name" value="' . htmlspecialchars($search) . '" placeholder="Buscar personagem..." class="form-control">
					<button type="submit" class="btn btn-primary">Buscar</button>
					<a href="?subtopic=adminpanel&amp;admin_module=character_management" class="btn btn-secondary">Limpar</a>
				</div>
			</form>
			<div class="table-section" style="padding:0;margin-top:15px;border:0;">
				<table class="admin-table">
					<thead><tr><th>Personagem</th><th>Conta</th><th>Nível</th><th>Vocação</th><th>Último acesso</th><th>Status</th></tr></thead>
					<tbody>';

if(isset($error))
	$main_content .= '<tr><td colspan="6" class="alert alert-error">' . htmlspecialchars($error) . '</td></tr>';
elseif(!empty($characters))
{
	foreach($characters as $character)
	{
		$status = $character['online_status'] ? '<span class="status-success">Online</span>' : '<span class="status-error">Offline</span>';
		$lastlogin = $character['lastlogin'] ? date('d/m/Y H:i', $character['lastlogin']) : 'Nunca';
		$vocation = isset($vocations[$character['vocation']]) ? $vocations[$character['vocation']] : (string)$character['vocation'];
		$main_content .= '<tr>
			<td><strong>' . ($character['account_type'] == 2 ? '[Tutor] ' : '') . htmlspecialchars($character['name']) . '</strong></td>
			<td>' . htmlspecialchars($character['account_name']) . '</td>
			<td>' . (int)$character['level'] . '</td>
			<td>' . htmlspecialchars($vocation) . '</td>
			<td>' . htmlspecialchars($lastlogin) . '</td>
			<td>' . $status . '</td>
		</tr>';
	}
}
else
{
	$main_content .= '<tr><td colspan="6" class="text-center">Nenhum personagem encontrado.</td></tr>';
}

$main_content .= '</tbody></table>';

if($total_pages > 1)
{
	$main_content .= '<div class="pagination"><div class="pagination-links">';
	for($i = max(1, $page - 2); $i <= min($total_pages, $page + 2); $i++)
	{
		$url = '?subtopic=adminpanel&amp;admin_module=character_management&amp;page=' . $i;
		if($search !== '')
			$url .= '&amp;filter_character_name=' . urlencode($search);
		$main_content .= $i === $page
			? '<span class="page-link active">' . $i . '</span>'
			: '<a class="page-link" href="' . $url . '">' . $i . '</a>';
	}
	$main_content .= '</div></div>';
}

$main_content .= '</div></div></div></div>';
?>
