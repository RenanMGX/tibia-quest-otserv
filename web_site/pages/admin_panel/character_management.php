<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - Character Management
// Enhanced character management with advanced features

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Gerenciar Personagens</h1>
		<p class="subtitle">Visualizar, editar e gerenciar personagens dos jogadores</p>
	</div>

	<div class="admin-content">

		<!-- Character Stats Overview -->
		<div class="stats-overview">
			<div class="stat-card bg-primary">
				<div class="stat-icon">⚔️</div>
				<div class="stat-info">
					<h3>Total de Personagens</h3>
					<p class="stat-value">1,248</p>
				</div>
			</div>

			<div class="stat-card bg-success">
				<div class="stat-icon">🏆</div>
				<div class="stat-info">
					<h3>Personagens em Guilda</h3>
					<p class="stat-value">342</p>
				</div>
			</div>

			<div class="stat-card bg-warning">
				<div class="stat-icon">🔥</div>
				<div class="stat-info">
					<h3>Personagens Premium</h3>
					<p class="stat-value">512</p>
				</div>
			</div>

			<div class="stat-card bg-info">
				<div class="stat-icon">📊</div>
				<div class="stat-info">
					<h3>Experiência Média</h3>
					<p class="stat-value">1,250,000</p>
				</div>
			</div>
		</div>

		<!-- Filters and Controls -->
		<div class="dashboard-card card-secondary" style="margin-bottom: 20px;">
			<div class="card-header">
				<h3><i class="fas fa-filter"></i> Filtros de Pesquisa</h3>
			</div>
			<div class="card-body">
				<form method="GET" class="filter-form">
					<input type="hidden" name="subtopic" value="adminpanel">
					<input type="hidden" name="admin_module" value="character_management">
					
					<div class="filter-group">
						<label for="filter_character_name">Nome do Personagem:</label>
						<input type="text" id="filter_character_name" name="filter_character_name" placeholder="Digite o nome..." class="form-control-small">
					</div>

					<div class="filter-group">
						<label for="filter_account_name">Conta:</label>
						<input type="text" id="filter_account_name" name="filter_account_name" placeholder="Nome da conta..." class="form-control-small">
					</div>

					<div class="filter-group">
						<label for="filter_vocation">Vocação:</label>
						<select id="filter_vocation" name="filter_vocation" class="form-control-small">
							<option value="">Todas</option>
							<option value="1">Sorcerer</option>
							<option value="2">Druid</option>
							<option value="3">Paladin</option>
							<option value="4">Knight</option>
						</select>
					</div>

					<div class="filter-group">
						<label for="filter_level">Nível:</label>
						<input type="number" id="filter_level" name="filter_level" placeholder="Nível..." class="form-control-small">
					</div>

					<div class="filter-group">
						<button type="submit" class="btn btn-secondary">Filtrar</button>
						<a href="?subtopic=adminpanel&admin_module=character_management" class="btn btn-secondary">Limpar</a>
					</div>
				</form>
			</div>
		</div>

		<!-- Characters Table -->
		<div class="dashboard-card card-secondary">
			<div class="card-header">
				<h3><i class="fas fa-users"></i> Personagens Registrados</h3>
			</div>
			<div class="card-body">
				<table class="admin-table">
					<thead>
						<tr>
							<th>Nome</th>
							<th>Conta</th>
							<th>Nível</th>
							<th>Vocação</th>
							<th>Localização</th>
							<th>Status</th>
							<th>Ações</th>
						</tr>
					</thead>
					<tbody>';

// Get filter parameters
$filters = array();
if(isset($_GET['filter_character_name']) && !empty($_GET['filter_character_name']))
	$filters['character_name'] = AdminPanel::sanitizeInput($_GET['filter_character_name']);

if(isset($_GET['filter_account_name']) && !empty($_GET['filter_account_name']))
	$filters['account_name'] = AdminPanel::sanitizeInput($_GET['filter_account_name']);
	
if(isset($_GET['filter_vocation']) && !empty($_GET['filter_vocation']))
	$filters['vocation'] = (int)$_GET['filter_vocation'];

if(isset($_GET['filter_level']) && !empty($_GET['filter_level']))
	$filters['level'] = (int)$_GET['filter_level'];

// Get pagination parameters
$page = isset($_GET['page']) && is_numeric($_GET['page']) ? (int)$_GET['page'] : 1;
$per_page = 20;
$offset = ($page - 1) * $per_page;

try
{
	// Simulate getting character data (this would connect to your database)
	$characters_data = array(
		array(
			'name' => 'PlayerOne',
			'account' => 'AccountOne',
			'level' => 120,
			'vocation' => 'Knight',
			'town' => 'Rookgaard',
			'status' => 'online'
		),
		array(
			'name' => 'PlayerTwo',
			'account' => 'AccountTwo',
			'level' => 95,
			'vocation' => 'Sorcerer',
			'town' => 'Thais',
			'status' => 'offline'
		),
		array(
			'name' => 'PlayerThree',
			'account' => 'AccountThree',
			'level' => 200,
			'vocation' => 'Druid',
			'town' => 'Carlin',
			'status' => 'online'
		),
		array(
			'name' => 'PlayerFour',
			'account' => 'AccountFour',
			'level' => 87,
			'vocation' => 'Paladin',
			'town' => 'Ankrahmun',
			'status' => 'offline'
		),
		array(
			'name' => 'PlayerFive',
			'account' => 'AccountFive',
			'level' => 350,
			'vocation' => 'Knight',
			'town' => 'Darashia',
			'status' => 'online'
		),
		array(
			'name' => 'PlayerSix',
			'account' => 'AccountSix',
			'level' => 65,
			'vocation' => 'Sorcerer',
			'town' => 'Liberty Bay',
			'status' => 'offline'
		),
		array(
			'name' => 'PlayerSeven',
			'account' => 'AccountSeven',
			'level' => 180,
			'vocation' => 'Druid',
			'town' => 'Port Hope',
			'status' => 'online'
		),
		array(
			'name' => 'PlayerEight',
			'account' => 'AccountEight',
			'level' => 110,
			'vocation' => 'Paladin',
			'town' => 'Yalahar',
			'status' => 'offline'
		),
		array(
			'name' => 'PlayerNine',
			'account' => 'AccountNine',
			'level' => 240,
			'vocation' => 'Knight',
			'town' => 'Farmine',
			'status' => 'online'
		),
		array(
			'name' => 'PlayerTen',
			'account' => 'AccountTen',
			'level' => 75,
			'vocation' => 'Sorcerer',
			'town' => 'Rathleton',
			'status' => 'offline'
		)
	);

	// Simulate pagination
	$total = count($characters_data);
	$total_pages = ceil($total / $per_page);
	
	if(!empty($characters_data))
	{
		foreach(array_slice($characters_data, $offset, $per_page) as $char)
		{
			$status_class = $char['status'] === 'online' ? 'status-success' : 'status-error';
			$status_text = $char['status'] === 'online' ? 'Online' : 'Offline';
			
			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($char['name']) . '</strong></td>
				<td>' . htmlspecialchars($char['account']) . '</td>
				<td>' . htmlspecialchars($char['level']) . '</td>
				<td>' . htmlspecialchars($char['vocation']) . '</td>
				<td>' . htmlspecialchars($char['town']) . '</td>
				<td><span class="' . $status_class . '">' . $status_text . '</span></td>
				<td>
					<a href="#" class="action-link">Editar</a> |
					<a href="#" class="action-link">Banir</a>
				</td>
			</tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="7" class="text-center">Nenhum personagem encontrado</td></tr>';
	}

	// Pagination (simulated)
	if($total_pages > 1)
	{
		$main_content .= '<tr>
			<td colspan="7" class="pagination-cell">
				<div class="pagination">
					<p>Página ' . $page . ' de ' . $total_pages . '</p>
					<div class="pagination-links">';
					
		if($page > 1)
		{
			$prev_page = $page - 1;
			$main_content .= '<a href="?subtopic=adminpanel&admin_module=character_management&page=' . $prev_page . '" class="page-link">« Anterior</a>';
		}

		// Show page numbers
		for($i = max(1, $page - 2); $i <= min($total_pages, $page + 2); $i++)
		{
			if($i == $page)
				$main_content .= '<span class="page-link active">' . $i . '</span>';
			else
				$main_content .= '<a href="?subtopic=adminpanel&admin_module=character_management&page=' . $i . '" class="page-link">' . $i . '</a>';
		}

		if($page < $total_pages)
		{
			$next_page = $page + 1;
			$main_content .= '<a href="?subtopic=adminpanel&admin_module=character_management&page=' . $next_page . '" class="page-link">Próximo »</a>';
		}

		$main_content .= '</div>
				</div>
			</td>
		</tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="7" class="text-center alert alert-error">Erro ao carregar personagens: ' . htmlspecialchars($e->getMessage()) . '</td></tr>';
}

$main_content .= '</tbody>
				</table>
			</div>
		</div>

		<!-- Character Actions -->
		<div class="dashboard-card card-secondary" style="margin-top: 20px;">
			<div class="card-header">
				<h3><i class="fas fa-tools"></i> Ações Rápidas</h3>
			</div>
			<div class="card-body">
				<div class="quick-actions-grid">
					<a href="#" class="quick-action-card">
						<div class="action-icon">🔄</div>
						<div class="action-text">Resetar Personagens</div>
					</a>
					<a href="#" class="quick-action-card">
						<div class="action-icon">📈</div>
						<div class="action-text">Aumentar Nível</div>
					</a>
					<a href="#" class="quick-action-card">
						<div class="action-icon">🛡️</div>
						<div class="action-text">Dar Itens</div>
					</a>
					<a href="#" class="quick-action-card">
						<div class="action-icon">🏰</div>
						<div class="action-text">Mover para Guilda</div>
					</a>
				</div>
			</div>
		</div>

	</div>
</div>';

// Add the CSS for the character management module
$main_content .= '<style>
.stats-overview {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
	gap: 20px;
	margin-bottom: 30px;
}

.stat-card {
	background: white;
	border-radius: 8px;
	padding: 20px;
	box-shadow: 0 4px 6px rgba(0,0,0,0.1);
	display: flex;
	align-items: center;
	transition: transform 0.3s ease, box-shadow 0.3s ease;
	border: 1px solid #D4C0A1;
}

.stat-card:hover {
	transform: translateY(-5px);
	box-shadow: 0 6px 12px rgba(0,0,0,0.15);
}

.stat-card.bg-primary { border-top: 4px solid #007bff; }
.stat-card.bg-success { border-top: 4px solid #28a745; }
.stat-card.bg-warning { border-top: 4px solid #ffc107; }
.stat-card.bg-info { border-top: 4px solid #17a2b8; }

.stat-icon {
	font-size: 32px;
	margin-right: 15px;
}

.stat-info h3 {
	margin: 0 0 5px 0;
	font-size: 14px;
	color: #666;
	font-weight: normal;
}

.stat-value {
	margin: 0;
	font-size: 24px;
	font-weight: bold;
	color: #333;
}

.filter-form {
	display: flex;
	gap: 15px;
	flex-wrap: wrap;
	align-items: flex-end;
}

.filter-group {
	display: flex;
	flex-direction: column;
	gap: 5px;
}

.filter-group label {
	font-weight: bold;
	font-size: 13px;
	color: #333;
}

.form-control-small {
	padding: 6px 10px;
	border: 1px solid #ddd;
	border-radius: 4px;
	font-size: 13px;
	min-width: 150px;
}

.form-control-small:focus {
	outline: none;
	border-color: #8b0000;
	box-shadow: 0 0 3px rgba(139, 0, 0, 0.3);
}

.pagination-cell {
	text-align: center;
	padding: 20px 0;
}

.pagination {
	margin-top: 20px;
	text-align: center;
	color: #666;
	font-size: 13px;
}

.pagination-links {
	margin-top: 10px;
	display: flex;
	gap: 5px;
	justify-content: center;
	flex-wrap: wrap;
}

.page-link {
	padding: 6px 10px;
	border: 1px solid #ddd;
	border-radius: 4px;
	text-decoration: none;
	color: #0066cc;
	background: white;
	font-size: 12px;
	transition: all 0.2s;
}

.page-link:hover {
	background-color: #f0e6d2;
	border-color: #8b0000;
}

.page-link.active {
	background-color: #8b0000;
	color: white;
	border-color: #8b0000;
	cursor: default;
}

.btn {
	display: inline-block;
	padding: 8px 15px;
	border: none;
	border-radius: 4px;
	font-size: 13px;
	font-weight: bold;
	text-decoration: none;
	cursor: pointer;
	transition: background-color 0.2s;
	margin-right: 5px;
	text-align: center;
}

.btn-secondary {
	background-color: #6c757d;
	color: white;
}

.btn-secondary:hover {
	background-color: #5a6268;
}

.alert {
	padding: 12px 15px;
	border-radius: 4px;
	margin-bottom: 15px;
	border-left: 4px solid;
}

.alert-error {
	background-color: #f8d7da;
	border-left-color: #dc3545;
	color: #721c24;
}

.quick-actions-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
	gap: 20px;
}

.quick-action-card {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 8px;
	padding: 20px 15px;
	text-align: center;
	text-decoration: none;
	transition: all 0.2s ease;
	color: #333;
}

.quick-action-card:hover {
	background-color: #8b0000;
	color: white;
	border-color: #8b0000;
	transform: translateY(-3px);
	box-shadow: 0 4px 8px rgba(0,0,0,0.1);
}

.action-icon {
	font-size: 24px;
	margin-bottom: 10px;
}

.action-text {
	font-size: 14px;
	font-weight: bold;
}

.status-success {
	color: #28a745;
	font-weight: bold;
}

.status-error {
	color: #dc3545;
	font-weight: bold;
}

</style>';
?>