<?php
if(!defined('INITIALIZED'))
	exit;

$stats = AdminPanel::getServerStats();
$accessible_modules = $admin_panel->getAccessibleModules();
$audit_logs = AdminPanel::getAuditLog(8, 0);

$moduleIcons = array(
	'dashboard' => 'grid',
	'accounts' => 'users',
	'character_management' => 'swords',
	'news' => 'newspaper',
	'audit_logs' => 'scroll',
	'permissions' => 'shield',
	'user_activity' => 'pulse',
	'item_search' => 'box',
	'server_systems' => 'pulse',
	'seasonal_events' => 'pulse'
);

$main_content .= '<div class="admin-shell">
	<aside class="admin-sidebar">
		<div class="admin-brand">
			<span class="admin-brand-mark">A</span>
			<div><strong>Administração</strong><small>' . htmlspecialchars(isset($config['admin_panel']['owner_display_name']) ? $config['admin_panel']['owner_display_name'] : 'Controle do servidor') . '</small></div>
		</div>
		<nav class="admin-nav" aria-label="Menu administrativo">';

foreach($accessible_modules as $module_key => $module_info)
{
	$active = $module_key === 'dashboard' ? ' active' : '';
	$icon = isset($moduleIcons[$module_key]) ? $moduleIcons[$module_key] : 'circle';
	$main_content .= '<a class="admin-nav-item' . $active . '" href="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($module_key) . '">
		<span class="admin-nav-icon" data-icon="' . htmlspecialchars($icon) . '"></span>
		<span>' . htmlspecialchars($module_info['name']) . '</span>
	</a>';
}

$main_content .= '<a class="admin-nav-item" href="?subtopic=accountmanagement"><span class="admin-nav-icon" data-icon="account"></span><span>Minha Conta</span></a>
		</nav>
	</aside>

	<main class="admin-workspace">
		<div class="admin-page-header">
			<div>
				<span class="admin-eyebrow">Central de administração</span>
				<h1>Visão geral</h1>
				<p>Bem-vindo, ' . htmlspecialchars($account_logged->getName()) . '. Aqui estão os principais indicadores do servidor.</p>
			</div>
			<a class="admin-header-link" href="?subtopic=adminpanel&amp;admin_module=accounts">Gerenciar contas</a>
		</div>

		<section class="admin-stat-grid">
			<article class="admin-stat-card">
				<div class="admin-stat-icon green">ON</div>
				<div><span>Jogadores online</span><strong>' . (int)$stats['online_players'] . '</strong></div>
			</article>
			<article class="admin-stat-card">
				<div class="admin-stat-icon blue">AC</div>
				<div><span>Total de contas</span><strong>' . (int)$stats['total_accounts'] . '</strong></div>
			</article>
			<article class="admin-stat-card">
				<div class="admin-stat-icon gold">CH</div>
				<div><span>Personagens</span><strong>' . (int)$stats['total_characters'] . '</strong></div>
			</article>
			<article class="admin-stat-card">
				<div class="admin-stat-icon red">BAN</div>
				<div><span>Bans ativos</span><strong>' . (int)$stats['active_bans'] . '</strong></div>
			</article>
		</section>

		<section class="admin-dashboard-grid">
			<article class="admin-panel-card admin-panel-wide">
				<div class="admin-panel-title"><div><span>Operações</span><h2>Ações rápidas</h2></div></div>
				<div class="admin-action-grid">';

foreach($accessible_modules as $module_key => $module_info)
{
	if($module_key === 'dashboard')
		continue;
	$icon = isset($moduleIcons[$module_key]) ? $moduleIcons[$module_key] : 'circle';
	$main_content .= '<a class="admin-action-item" href="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($module_key) . '">
		<span class="admin-action-icon" data-icon="' . htmlspecialchars($icon) . '">' . strtoupper(substr($module_info['name'], 0, 1)) . '</span>
		<span><strong>' . htmlspecialchars($module_info['name']) . '</strong><small>Acessar módulo</small></span>
	</a>';
}

$main_content .= '</div>
			</article>

			<article class="admin-panel-card">
				<div class="admin-panel-title"><div><span>Sistema</span><h2>Estado dos serviços</h2></div></div>
				<div class="admin-status-list">
					<div><span><i class="admin-status-dot online"></i>Website</span><strong class="status-ok">Online</strong></div>
					<div><span><i class="admin-status-dot online"></i>Banco de dados</span><strong class="status-ok">Conectado</strong></div>
					<div><span><i class="admin-status-dot ' . ($config['status']['serverStatus_online'] == 1 ? 'online' : 'offline') . '"></i>Servidor do jogo</span><strong>' . ($config['status']['serverStatus_online'] == 1 ? 'Online - ' . (int)$config['status']['serverStatus_players'] . ' jogadores' : 'Offline') . '</strong></div>
				</div>
			</article>

			<article class="admin-panel-card admin-panel-wide">
				<div class="admin-panel-title">
					<div><span>Auditoria</span><h2>Atividades recentes</h2></div>
					<a href="?subtopic=adminpanel&amp;admin_module=audit_logs">Ver tudo</a>
				</div>
				<div class="admin-table-wrap">
					<table class="admin-table">
						<thead><tr><th>Administrador</th><th>Ação</th><th>Detalhes</th><th>Data</th><th>Status</th></tr></thead>
						<tbody>';

if(!empty($audit_logs))
{
	foreach($audit_logs as $log)
	{
		$status = $log['success'] ? '<span class="status-success">Sucesso</span>' : '<span class="status-error">Erro</span>';
		$main_content .= '<tr>
			<td><strong>' . htmlspecialchars($log['admin_name']) . '</strong></td>
			<td>' . htmlspecialchars($log['action']) . '</td>
			<td>' . htmlspecialchars(mb_substr($log['details'], 0, 70)) . '</td>
			<td>' . htmlspecialchars(date('d/m/Y H:i', strtotime($log['created_at']))) . '</td>
			<td>' . $status . '</td>
		</tr>';
	}
}
else
{
	$main_content .= '<tr><td colspan="5" class="text-center">Nenhuma ação registrada.</td></tr>';
}

$main_content .= '</tbody></table>
				</div>
			</article>
		</section>
	</main>
</div>';
?>
