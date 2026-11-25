<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - Dashboard
// This is the main overview page for administrators

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Painel Administrativo</h1>
		<p class="subtitle">Bem-vindo, ' . htmlspecialchars($account_logged->getName()) . '!</p>
	</div>

	<div class="admin-content">
		<div class="dashboard-grid">
			<!-- Server Statistics -->
			<div class="dashboard-card">
				<div class="card-header">
					<h3>Informações do Servidor</h3>
				</div>
				<div class="card-body">
					<div class="stat-item">
						<span class="stat-label">Jogadores Online:</span>
						<span class="stat-value">--</span>
					</div>
					<div class="stat-item">
						<span class="stat-label">Total de Contas:</span>
						<span class="stat-value">--</span>
					</div>
					<div class="stat-item">
						<span class="stat-label">Total de Personagens:</span>
						<span class="stat-value">--</span>
					</div>
					<div class="stat-item">
						<span class="stat-label">Status do Banco:</span>
						<span class="stat-value stat-online">✓ Online</span>
					</div>
				</div>
			</div>

			<!-- Quick Actions -->
			<div class="dashboard-card">
				<div class="card-header">
					<h3>Ações Rápidas</h3>
				</div>
				<div class="card-body">
					<ul class="quick-actions-list">';

$accessible_modules = $admin_panel->getAccessibleModules();

foreach($accessible_modules as $module_key => $module_info)
{
	$main_content .= '<li>
						<a href="?subtopic=adminpanel&admin_module=' . htmlspecialchars($module_key) . '" class="action-link">
							<span class="action-icon">🔗</span>
							<span class="action-text">' . htmlspecialchars($module_info['name']) . '</span>
						</a>
					</li>';
}

$main_content .= '</ul>
				</div>
			</div>

			<!-- Recent Admin Actions -->
			<div class="dashboard-card full-width">
				<div class="card-header">
					<h3>Ações Recentes</h3>
				</div>
				<div class="card-body">
					<table class="admin-table">
						<thead>
							<tr>
								<th>Data/Hora</th>
								<th>Admin</th>
								<th>Ação</th>
								<th>Detalhes</th>
								<th>Status</th>
							</tr>
						</thead>
						<tbody>';

// Get recent audit logs
$audit_logs = AdminPanel::getAuditLog(10, 0);

if(!empty($audit_logs))
{
	foreach($audit_logs as $log)
	{
		$status = $log['success'] ? '<span class="status-success">✓ Sucesso</span>' : '<span class="status-error">✗ Erro</span>';
		$main_content .= '<tr>
							<td>' . htmlspecialchars(date('d/m/Y H:i:s', strtotime($log['created_at']))) . '</td>
							<td>' . htmlspecialchars($log['admin_name']) . '</td>
							<td>' . htmlspecialchars($log['action']) . '</td>
							<td>' . htmlspecialchars(substr($log['details'], 0, 50)) . '...</td>
							<td>' . $status . '</td>
						</tr>';
	}
}
else
{
	$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma ação registrada</td></tr>';
}

$main_content .= '</tbody>
					</table>
				</div>
			</div>

			<!-- System Status -->
			<div class="dashboard-card">
				<div class="card-header">
					<h3>Estado do Sistema</h3>
				</div>
				<div class="card-body">
					<div class="status-item">
						<span class="status-label">Database:</span>
						<span class="status-badge status-online">Online</span>
					</div>
					<div class="status-item">
						<span class="status-label">Game Server:</span>
						<span class="status-badge status-unknown">Verificando...</span>
					</div>
					<div class="status-item">
						<span class="status-label">Web Server:</span>
						<span class="status-badge status-online">Online</span>
					</div>
				</div>
			</div>

			<!-- Admin Settings -->
			<div class="dashboard-card">
				<div class="card-header">
					<h3>Configurações</h3>
				</div>
				<div class="card-body">
					<ul class="settings-list">
											<li><a href="?subtopic=adminpanel&admin_module=permissions">Gerenciar Permissões</a></li>
											<li><a href="?subtopic=adminpanel&admin_module=audit_logs">Ver Logs Completos</a></li>
						<li><a href="?subtopic=accountmanagement">Minha Conta</a></li>
					</ul>
				</div>
			</div>
		</div>
	</div>
</div>

<style>
.admin-container {
	max-width: 1200px;
	margin: 20px auto;
	padding: 20px;
}

.admin-header {
	text-align: center;
	margin-bottom: 30px;
	border-bottom: 2px solid #D4C0A1;
	padding-bottom: 20px;
}

.admin-header h1 {
	font-size: 28px;
	margin: 0 0 10px 0;
	color: #333;
}

.admin-header .subtitle {
	color: #666;
	font-size: 14px;
	margin: 0;
}

.admin-content {
	background: #F1E0C6;
	padding: 20px;
	border-radius: 4px;
	border: 1px solid #D4C0A1;
}

.dashboard-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
	gap: 20px;
	margin-top: 20px;
}

.dashboard-card {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 4px;
	box-shadow: 0 2px 4px rgba(0,0,0,0.1);
	overflow: hidden;
}

.dashboard-card.full-width {
	grid-column: 1 / -1;
}

.card-header {
	background: #D4C0A1;
	padding: 15px;
	border-bottom: 1px solid #c9b896;
}

.card-header h3 {
	margin: 0;
	font-size: 16px;
	color: #333;
}

.card-body {
	padding: 15px;
	background: white;
}

.stat-item {
	display: flex;
	justify-content: space-between;
	padding: 8px 0;
	border-bottom: 1px solid #eee;
}

.stat-item:last-child {
	border-bottom: none;
}

.stat-label {
	font-weight: bold;
	color: #666;
}

.stat-value {
	color: #333;
}

.stat-online {
	color: #28a745;
	font-weight: bold;
}

.quick-actions-list {
	list-style: none;
	padding: 0;
	margin: 0;
}

.action-link {
	display: flex;
	align-items: center;
	padding: 10px;
	text-decoration: none;
	color: #333;
	border-radius: 4px;
	margin-bottom: 5px;
	transition: background-color 0.2s;
}

.action-link:hover {
	background-color: #f0e6d2;
	color: #8b0000;
}

.action-icon {
	margin-right: 10px;
	font-size: 16px;
}

.admin-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 13px;
}

.admin-table thead {
	background: #D4C0A1;
	border-bottom: 2px solid #c9b896;
}

.admin-table th {
	padding: 10px;
	text-align: left;
	font-weight: bold;
	color: #333;
}

.admin-table td {
	padding: 8px 10px;
	border-bottom: 1px solid #eee;
}

.admin-table tbody tr:hover {
	background-color: #f9f7f3;
}

.text-center {
	text-align: center;
	color: #999;
}

.status-item {
	display: flex;
	justify-content: space-between;
	padding: 8px 0;
	border-bottom: 1px solid #eee;
}

.status-item:last-child {
	border-bottom: none;
}

.status-label {
	font-weight: bold;
	color: #666;
}

.status-badge {
	padding: 4px 8px;
	border-radius: 3px;
	font-size: 12px;
	font-weight: bold;
	color: white;
}

.status-online {
	background-color: #28a745;
}

.status-error {
	background-color: #dc3545;
}

.status-unknown {
	background-color: #ffc107;
	color: #333;
}

.status-success {
	color: #28a745;
	font-weight: bold;
}

.settings-list {
	list-style: none;
	padding: 0;
	margin: 0;
}

.settings-list li {
	padding: 8px 0;
	border-bottom: 1px solid #eee;
}

.settings-list li:last-child {
	border-bottom: none;
}

.settings-list a {
	color: #0066cc;
	text-decoration: none;
}

.settings-list a:hover {
	text-decoration: underline;
}
</style>';
?>
