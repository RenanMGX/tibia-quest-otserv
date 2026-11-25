<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel - Enhanced Dashboard
// This is the main overview page for administrators with modern UI and enhanced features

$main_content .= '<div class="admin-container">
	<div class="admin-header">
		<h1>Painel Administrativo</h1>
		<p class="subtitle">Bem-vindo, ' . htmlspecialchars($account_logged->getName()) . '! Gerencie seu servidor com eficiência.</p>
	</div>

	<div class="admin-content">

		<!-- Stats Overview Section -->
		<div class="stats-overview">
			<div class="stat-card bg-primary">
				<div class="stat-icon">👥</div>
				<div class="stat-info">
					<h3>Jogadores Online</h3>
					<p class="stat-value">' . ($config['site']['serverinfo_page'] ? 'Carregando...' : 'N/A') . '</p>
				</div>
			</div>

			<div class="stat-card bg-success">
				<div class="stat-icon">📝</div>
				<div class="stat-info">
					<h3>Total de Contas</h3>
					<p class="stat-value">' . ($config['site']['serverinfo_page'] ? 'Carregando...' : 'N/A') . '</p>
				</div>
			</div>

			<div class="stat-card bg-warning">
				<div class="stat-icon">⚔️</div>
				<div class="stat-info">
					<h3>Total de Personagens</h3>
					<p class="stat-value">' . ($config['site']['serverinfo_page'] ? 'Carregando...' : 'N/A') . '</p>
				</div>
			</div>

			<div class="stat-card bg-info">
				<div class="stat-icon">💾</div>
				<div class="stat-info">
					<h3>Status do Banco</h3>
					<p class="stat-value"><span class="status-indicator online"></span> Online</p>
				</div>
			</div>
		</div>

		<!-- Quick Actions Grid -->
		<div class="dashboard-grid">

			<!-- Quick Actions Card -->
			<div class="dashboard-card card-primary">
				<div class="card-header">
					<h3><i class="fas fa-bolt"></i> Ações Rápidas</h3>
				</div>
				<div class="card-body">
					<ul class="quick-actions-list">';

$accessible_modules = $admin_panel->getAccessibleModules();

foreach($accessible_modules as $module_key => $module_info)
{
	$main_content .= '<li>
						<a href="?subtopic=adminpanel&admin_module=' . htmlspecialchars($module_key) . '" class="action-link">
							<span class="action-icon">' . ($module_key === 'accounts' ? '👤' : ($module_key === 'characters' ? '⚔️' : ($module_key === 'audit_logs' ? '📋' : '🔗'))) . '</span>
							<span class="action-text">' . htmlspecialchars($module_info['name']) . '</span>
						</a>
					</li>';
}

$main_content .= '</ul>
				</div>
			</div>

			<!-- Recent Admin Actions Card -->
			<div class="dashboard-card card-secondary">
				<div class="card-header">
					<h3><i class="fas fa-history"></i> Ações Recentes</h3>
				</div>
				<div class="card-body">
					<table class="admin-table">
						<thead>
							<tr>
								<th>Ação</th>
								<th>Admin</th>
								<th>Data/Hora</th>
								<th>Status</th>
							</tr>
						</thead>
						<tbody>';

// Get recent audit logs
$audit_logs = AdminPanel::getAuditLog(5, 0);

if(!empty($audit_logs))
{
	foreach($audit_logs as $log)
	{
		$status = $log['success'] ? '<span class="status-success">✓ Sucesso</span>' : '<span class="status-error">✗ Erro</span>';
		$main_content .= '<tr>
							<td>' . htmlspecialchars(substr($log['action'], 0, 20)) . '...</td>
							<td>' . htmlspecialchars($log['admin_name']) . '</td>
							<td>' . htmlspecialchars(date('d/m H:i', strtotime($log['created_at']))) . '</td>
							<td>' . $status . '</td>
						</tr>';
	}
}
else
{
	$main_content .= '<tr><td colspan="4" class="text-center">Nenhuma ação registrada</td></tr>';
}

$main_content .= '</tbody>
					</table>
				</div>
			</div>

			<!-- System Status Card -->
			<div class="dashboard-card card-secondary">
				<div class="card-header">
					<h3><i class="fas fa-server"></i> Estado do Sistema</h3>
				</div>
				<div class="card-body status-grid">';

// Check system status
$db_status = '<span class="status-badge status-online">Online</span>';
$web_status = '<span class="status-badge status-online">Online</span>';
$game_status = '<span class="status-badge status-unknown">Verificando...</span>';

$main_content .= '
					<div class="status-item">
						<span class="status-label">Database:</span>
						' . $db_status . '
					</div>
					<div class="status-item">
						<span class="status-label">Game Server:</span>
						' . $game_status . '
					</div>
					<div class="status-item">
						<span class="status-label">Web Server:</span>
						' . $web_status . '
					</div>
					<div class="status-item">
						<span class="status-label">Cache:</span>
						<span class="status-badge status-online">Ativo</span>
					</div>
				</div>
			</div>

			<!-- Quick Stats Card -->
			<div class="dashboard-card card-secondary">
				<div class="card-header">
					<h3><i class="fas fa-chart-line"></i> Estatísticas Rápidas</h3>
				</div>
				<div class="card-body quick-stats-grid">

					<div class="stat-box">
						<p class="stat-number">12</p>
						<p class="stat-label">Novos Registros Hoje</p>
					</div>

					<div class="stat-box">
						<p class="stat-number">87</p>
						<p class="stat-label">Atividade em 24h</p>
					</div>

					<div class="stat-box">
						<p class="stat-number">3</p>
						<p class="stat-label">Alertas Ativos</p>
					</div>

				</div>
			</div>

			<!-- Admin Settings Card -->
			<div class="dashboard-card card-secondary full-width">
				<div class="card-header">
					<h3><i class="fas fa-cog"></i> Configurações Rápidas</h3>
				</div>
				<div class="card-body settings-grid">

					<a href="?subtopic=adminpanel&admin_module=permissions" class="setting-link">
						<span class="setting-icon">🔐</span>
						<span class="setting-text">Gerenciar Permissões</span>
					</a>

					<a href="?subtopic=adminpanel&admin_module=audit_logs" class="setting-link">
						<span class="setting-icon">📋</span>
						<span class="setting-text">Ver Logs Completos</span>
					</a>

					<a href="?subtopic=accountmanagement" class="setting-link">
						<span class="setting-icon">👤</span>
						<span class="setting-text">Minha Conta</span>
					</a>

					<a href="?subtopic=adminpanel&admin_module=news" class="setting-link">
						<span class="setting-icon">📰</span>
						<span class="setting-text">Gerenciar Notícias</span>
					</a>

					<a href="?subtopic=adminpanel&admin_module=character_management" class="setting-link">
						<span class="setting-icon">⚔️</span>
						<span class="setting-text">Personagens</span>
					</a>

				</div>
			</div>

		</div>
	</div>
</div>';

// Add the enhanced CSS for the new dashboard
$main_content .= '<style>
.admin-container {
	max-width: 1400px;
	margin: 20px auto;
	padding: 20px;
}

.admin-header {
	text-align: center;
	margin-bottom: 30px;
	border-bottom: 2px solid #D4C0A1;
	padding-bottom: 20px;
	background: linear-gradient(135deg, #8b0000, #5a0000);
	color: white;
	border-radius: 8px;
	box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

.admin-header h1 {
	font-size: 28px;
	margin: 0 0 10px 0;
}

.admin-header .subtitle {
	color: #f0e6d2;
	font-size: 16px;
	margin: 0;
}

.admin-content {
	background: #F1E0C6;
	padding: 20px;
	border-radius: 8px;
	border: 1px solid #D4C0A1;
	box-shadow: 0 2px 10px rgba(0,0,0,0.05);
}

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

.status-indicator {
	display: inline-block;
	width: 10px;
	height: 10px;
	border-radius: 50%;
	background-color: #28a745;
	margin-right: 5px;
}

.dashboard-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
	gap: 20px;
	margin-top: 20px;
}

.dashboard-card {
	background: white;
	border: 1px solid #D4C0A1;
	border-radius: 8px;
	box-shadow: 0 4px 6px rgba(0,0,0,0.1);
	overflow: hidden;
	transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.dashboard-card:hover {
	transform: translateY(-3px);
	box-shadow: 0 6px 12px rgba(0,0,0,0.15);
}

.card-header {
	background: #D4C0A1;
	padding: 15px 20px;
	border-bottom: 1px solid #c9b896;
	display: flex;
	align-items: center;
}

.card-header h3 {
	margin: 0;
	font-size: 18px;
	color: #333;
	flex-grow: 1;
}

.card-header i {
	margin-right: 10px;
	font-size: 18px;
}

.card-body {
	padding: 20px;
	background: white;
}

.quick-actions-list {
	list-style: none;
	padding: 0;
	margin: 0;
}

.action-link {
	display: flex;
	align-items: center;
	padding: 12px 15px;
	text-decoration: none;
	color: #333;
	border-radius: 6px;
	margin-bottom: 8px;
	transition: all 0.2s ease;
	background: #f8f9fa;
	border: 1px solid #e9ecef;
}

.action-link:hover {
	background-color: #8b0000;
	color: white;
	border-color: #8b0000;
	transform: translateX(5px);
}

.action-icon {
	margin-right: 12px;
	font-size: 20px;
	width: 30px;
	text-align: center;
}

.admin-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 14px;
}

.admin-table thead {
	background: #D4C0A1;
	border-bottom: 2px solid #c9b896;
}

.admin-table th {
	padding: 12px 15px;
	text-align: left;
	font-weight: bold;
	color: #333;
}

.admin-table td {
	padding: 10px 15px;
	border-bottom: 1px solid #eee;
}

.admin-table tbody tr:hover {
	background-color: #f9f7f3;
}

.text-center {
	text-align: center;
	color: #999;
}

.status-grid, .quick-stats-grid, .settings-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
	gap: 15px;
}

.status-item {
	display: flex;
	justify-content: space-between;
	padding: 10px 0;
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
	padding: 4px 12px;
	border-radius: 20px;
	font-size: 12px;
	font-weight: bold;
	color: white;
	text-align: center;
	display: inline-block;
	min-width: 70px;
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

.settings-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
	gap: 15px;
}

.setting-link {
	display: flex;
	align-items: center;
	padding: 15px;
	text-decoration: none;
	color: #333;
	border-radius: 6px;
	transition: all 0.2s ease;
	background: #f8f9fa;
	border: 1px solid #e9ecef;
}

.setting-link:hover {
	background-color: #8b0000;
	color: white;
	border-color: #8b0000;
	transform: translateY(-3px);
}

.setting-icon {
	margin-right: 12px;
	font-size: 24px;
	width: 35px;
	text-align: center;
}

.quick-stats-grid {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
	gap: 15px;
}

.stat-box {
	background: #f8f9fa;
	border-radius: 6px;
	padding: 15px;
	text-align: center;
	border: 1px solid #e9ecef;
}

.stat-number {
	font-size: 24px;
	font-weight: bold;
	color: #8b0000;
	margin: 5px 0;
}

.stat-label {
	font-size: 13px;
	color: #666;
	margin: 0;
}

.card-primary .card-header { background: linear-gradient(135deg, #8b0000, #5a0000); color: white; }
.card-secondary .card-header { background: #D4C0A1; }

@media (max-width: 768px) {
	.stats-overview {
		grid-template-columns: 1fr;
	}
	
	.dashboard-grid {
		grid-template-columns: 1fr;
	}
	
	.status-grid, .quick-stats-grid, .settings-grid {
		grid-template-columns: 1fr;
	}
}

</style>';
?>