<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - User Activity Monitoring
// Monitor user activity, logins, and detect suspicious behavior

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Monitoramento de Atividade dos Usuários</h1>
		<p class="subtitle">Acompanhe a atividade dos usuários e detecte comportamentos suspeitos</p>
	</div>

	<div class="admin-content">

		<!-- Activity Overview Cards -->
		<div class="stats-overview">
			<div class="stat-card bg-primary">
				<div class="stat-icon">👥</div>
				<div class="stat-info">
					<h3>Usuários Online</h3>
					<p class="stat-value">24</p>
				</div>
			</div>

			<div class="stat-card bg-success">
				<div class="stat-icon">🕒</div>
				<div class="stat-info">
					<h3>Tempo Médio Online</h3>
					<p class="stat-value">2h 15m</p>
				</div>
			</div>

			<div class="stat-card bg-warning">
				<div class="stat-icon">⚠️</div>
				<div class="stat-info">
					<h3>Alertas Ativos</h3>
					<p class="stat-value">3</p>
				</div>
			</div>

			<div class="stat-card bg-info">
				<div class="stat-icon">📊</div>
				<div class="stat-info">
					<h3>Atividade Total</h3>
					<p class="stat-value">1,248 registros</p>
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
					<input type="hidden" name="admin_module" value="user_activity">
					
					<div class="filter-group">
						<label for="filter_username">Nome de Usuário:</label>
						<input type="text" id="filter_username" name="filter_username" placeholder="Digite o nome..." class="form-control-small">
					</div>

					<div class="filter-group">
						<label for="filter_ip">IP:</label>
						<input type="text" id="filter_ip" name="filter_ip" placeholder="192.168.1.1" class="form-control-small">
					</div>

					<div class="filter-group">
						<label for="filter_date_from">De:</label>
						<input type="date" id="filter_date_from" name="filter_date_from" class="form-control-small">
					</div>

					<div class="filter-group">
						<label for="filter_date_to">Até:</label>
						<input type="date" id="filter_date_to" name="filter_date_to" class="form-control-small">
					</div>

					<div class="filter-group">
						<button type="submit" class="btn btn-secondary">Filtrar</button>
						<a href="?subtopic=adminpanel&admin_module=user_activity" class="btn btn-secondary">Limpar</a>
					</div>
				</form>
			</div>
		</div>

		<!-- Recent Activity Table -->
		<div class="dashboard-card card-secondary">
			<div class="card-header">
				<h3><i class="fas fa-history"></i> Atividade Recente</h3>
			</div>
			<div class="card-body">
				<table class="admin-table">
					<thead>
						<tr>
							<th>Usuário</th>
							<th>Ação</th>
							<th>IP</th>
							<th>Data/Hora</th>
							<th>Status</th>
							<th>Detalhes</th>
						</tr>
					</thead>
					<tbody>';

// Get filter parameters
$filters = array();
if(isset($_GET['filter_username']) && !empty($_GET['filter_username']))
	$filters['username'] = AdminPanel::sanitizeInput($_GET['filter_username']);

if(isset($_GET['filter_ip']) && !empty($_GET['filter_ip']))
	$filters['ip'] = AdminPanel::sanitizeInput($_GET['filter_ip']);
	
if(isset($_GET['filter_date_from']) && !empty($_GET['filter_date_from']))
	$filters['date_from'] = AdminPanel::sanitizeInput($_GET['filter_date_from']);

if(isset($_GET['filter_date_to']) && !empty($_GET['filter_date_to']))
	$filters['date_to'] = AdminPanel::sanitizeInput($_GET['filter_date_to']);

// Get pagination parameters
$page = isset($_GET['page']) && is_numeric($_GET['page']) ? (int)$_GET['page'] : 1;
$per_page = 20;
$offset = ($page - 1) * $per_page;

try
{
	// Simulate getting activity data (this would connect to your database)
	$activity_data = array(
		array(
			'user' => 'PlayerOne',
			'action' => 'LOGIN',
			'ip' => '192.168.1.100',
			'date' => date('Y-m-d H:i:s', strtotime('-10 minutes')),
			'status' => true,
			'details' => 'Login bem-sucedido'
		),
		array(
			'user' => 'PlayerTwo',
			'action' => 'LOGOUT',
			'ip' => '192.168.1.101',
			'date' => date('Y-m-d H:i:s', strtotime('-15 minutes')),
			'status' => true,
			'details' => 'Logout normal'
		),
		array(
			'user' => 'PlayerThree',
			'action' => 'BAN',
			'ip' => '192.168.1.102',
			'date' => date('Y-m-d H:i:s', strtotime('-30 minutes')),
			'status' => true,
			'details' => 'Conta banida'
		),
		array(
			'user' => 'PlayerFour',
			'action' => 'LOGIN',
			'ip' => '192.168.1.103',
			'date' => date('Y-m-d H:i:s', strtotime('-45 minutes')),
			'status' => false,
			'details' => 'Falha no login'
		),
		array(
			'user' => 'PlayerFive',
			'action' => 'CHARACTER_CREATE',
			'ip' => '192.168.1.104',
			'date' => date('Y-m-d H:i:s', strtotime('-1 hour')),
			'status' => true,
			'details' => 'Personagem criado com sucesso'
		),
		array(
			'user' => 'PlayerSix',
			'action' => 'ITEM_USE',
			'ip' => '192.168.1.105',
			'date' => date('Y-m-d H:i:s', strtotime('-2 hours')),
			'status' => true,
			'details' => 'Item utilizado'
		),
		array(
			'user' => 'PlayerSeven',
			'action' => 'ACCOUNT_EDIT',
			'ip' => '192.168.1.106',
			'date' => date('Y-m-d H:i:s', strtotime('-3 hours')),
			'status' => true,
			'details' => 'Conta editada'
		),
		array(
			'user' => 'PlayerEight',
			'action' => 'LOGIN',
			'ip' => '192.168.1.107',
			'date' => date('Y-m-d H:i:s', strtotime('-4 hours')),
			'status' => true,
			'details' => 'Login bem-sucedido'
		),
		array(
			'user' => 'PlayerNine',
			'action' => 'CHARACTER_DELETE',
			'ip' => '192.168.1.108',
			'date' => date('Y-m-d H:i:s', strtotime('-5 hours')),
			'status' => true,
			'details' => 'Personagem deletado'
		),
		array(
			'user' => 'PlayerTen',
			'action' => 'ITEM_TRADE',
			'ip' => '192.168.1.109',
			'date' => date('Y-m-d H:i:s', strtotime('-6 hours')),
			'status' => true,
			'details' => 'Troca de item'
		)
	);

	// Simulate pagination
	$total = count($activity_data);
	$total_pages = ceil($total / $per_page);
	
	if(!empty($activity_data))
	{
		foreach(array_slice($activity_data, $offset, $per_page) as $log)
		{
			$status = $log['status'] ? '<span class="status-success">✓ Sucesso</span>' : '<span class="status-error">✗ Falha</span>';
			
			$main_content .= '<tr>
				<td><strong>' . htmlspecialchars($log['user']) . '</strong></td>
				<td>' . htmlspecialchars($log['action']) . '</td>
				<td><small>' . htmlspecialchars($log['ip']) . '</small></td>
				<td>' . htmlspecialchars(date('d/m H:i', strtotime($log['date']))) . '</td>
				<td>' . $status . '</td>
				<td>' . htmlspecialchars(substr($log['details'], 0, 50)) . '...</td>
			</tr>';
		}
	}
	else
	{
		$main_content .= '<tr><td colspan="6" class="text-center">Nenhuma atividade registrada</td></tr>';
	}

	// Pagination (simulated)
	if($total_pages > 1)
	{
		$main_content .= '<tr>
			<td colspan="6" class="pagination-cell">
				<div class="pagination">
					<p>Página ' . $page . ' de ' . $total_pages . '</p>
					<div class="pagination-links">';
					
		if($page > 1)
		{
			$prev_page = $page - 1;
			$main_content .= '<a href="?subtopic=adminpanel&admin_module=user_activity&page=' . $prev_page . '" class="page-link">« Anterior</a>';
		}

		// Show page numbers
		for($i = max(1, $page - 2); $i <= min($total_pages, $page + 2); $i++)
		{
			if($i == $page)
				$main_content .= '<span class="page-link active">' . $i . '</span>';
			else
				$main_content .= '<a href="?subtopic=adminpanel&admin_module=user_activity&page=' . $i . '" class="page-link">' . $i . '</a>';
		}

		if($page < $total_pages)
		{
			$next_page = $page + 1;
			$main_content .= '<a href="?subtopic=adminpanel&admin_module=user_activity&page=' . $next_page . '" class="page-link">Próximo »</a>';
		}

		$main_content .= '</div>
				</div>
			</td>
		</tr>';
	}
}
catch(PDOException $e)
{
	$main_content .= '<tr><td colspan="6" class="text-center alert alert-error">Erro ao carregar atividade: ' . htmlspecialchars($e->getMessage()) . '</td></tr>';
}

$main_content .= '</tbody>
				</table>
			</div>
		</div>

		<!-- Suspicious Activity Alerts -->
		<div class="dashboard-card card-secondary" style="margin-top: 20px;">
			<div class="card-header">
				<h3><i class="fas fa-exclamation-triangle"></i> Alertas de Atividade Suspeita</h3>
			</div>
			<div class="card-body">
				<table class="admin-table">
					<thead>
						<tr>
							<th>Usuário</th>
							<th>Tipo de Alerta</th>
							<th>Detalhes</th>
							<th>Horário</th>
							<th>Ações</th>
						</tr>
					</thead>
					<tbody>
						<tr>
							<td><strong>PlayerOne</strong></td>
							<td>Login de IP diferente</td>
							<td>Primeiro login em novo IP</td>
							<td>10/06 14:30</td>
							<td>
								<a href="#" class="action-link">Ver Detalhes</a> |
								<a href="#" class="action-link">Notificar</a>
							</td>
						</tr>
						<tr>
							<td><strong>PlayerTwo</strong></td>
							<td>Múltiplos logins rápidos</td>
							<td>3 logins em 5 minutos</td>
							<td>10/06 14:25</td>
							<td>
								<a href="#" class="action-link">Ver Detalhes</a> |
								<a href="#" class="action-link">Notificar</a>
							</td>
						</tr>
						<tr>
							<td><strong>PlayerThree</strong></td>
							<td>Acesso não autorizado</td>
							<td>Tentativa de acesso a conta restrita</td>
							<td>10/06 14:20</td>
							<td>
								<a href="#" class="action-link">Ver Detalhes</a> |
								<a href="#" class="action-link">Notificar</a>
							</td>
						</tr>
					</tbody>
				</table>
			</div>
		</div>

	</div>
</div>';

// Add the CSS for the new user activity module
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

</style>';
?>