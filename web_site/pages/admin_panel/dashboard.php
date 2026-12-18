<?php
if(!defined('INITIALIZED'))
	exit;

$stats = AdminPanel::getServerStats();
$accessible_modules = $admin_panel->getAccessibleModules();
$canViewAudit = $admin_panel->hasPermission('view_audit');
$audit_logs = $canViewAudit ? AdminPanel::getAuditLog(8, 0) : array();
$activeSeasonal = class_exists('SeasonalEvents') ? SeasonalEvents::getActiveEvent($SQL) : null;
$serverOnline = isset($config['status']['serverStatus_online']) && $config['status']['serverStatus_online'] == 1;
$playersOnlineCount = $serverOnline ? (int)$config['status']['serverStatus_players'] : (int)(isset($stats['online_players']) ? $stats['online_players'] : 0);

$moduleCards = array(
	'accounts' => array('group' => 'Jogadores & Contas', 'icon' => 'images/menu/icon-account.gif', 'desc' => 'Consultar, banir e gerenciar contas.'),
	'character_management' => array('group' => 'Jogadores & Contas', 'icon' => 'images/menu/icon-community.gif', 'desc' => 'Moderação e gestão de personagens.'),
	'tutors' => array('group' => 'Equipe & Suporte', 'icon' => 'images/menu/icon-library.gif', 'desc' => 'Gerenciar Tutores e Senior Tutors.'),
	'staff_management' => array('group' => 'Equipe & Suporte', 'icon' => 'images/menu/icon-support.gif', 'desc' => 'Cargos: Tutor, Senior Tutor, GM, CM, GOD e GOD Owner.'),
	'news' => array('group' => 'Conteúdo & Mundo', 'icon' => 'images/menu/icon-news.gif', 'desc' => 'Publicar notícias e comunicados no site.'),
	'item_search' => array('group' => 'Conteúdo & Mundo', 'icon' => 'images/menu/icon-shops.gif', 'desc' => 'Consultar IDs e atributos de items.xml.'),
	'seasonal_events' => array('group' => 'Servidor & Eventos', 'icon' => 'images/menu/bicon-events.gif', 'desc' => 'Controlar Natal, Ano Novo, XP bônus e tema.'),
	'server_systems' => array('group' => 'Servidor & Eventos', 'icon' => 'images/menu/quests.png', 'desc' => 'Ativar/desativar sistemas e reiniciar Docker.'),
	'server_commands' => array('group' => 'Servidor & Eventos', 'icon' => 'images/content/info.gif', 'desc' => 'Salvar, limpar mapa, reload, raids e broadcast.'),
	'audit_logs' => array('group' => 'Segurança', 'icon' => 'images/content/scroll.gif', 'desc' => 'Auditoria completa das ações da equipe.'),
	'permissions' => array('group' => 'Segurança', 'icon' => 'images/content/attentionsign.gif', 'desc' => 'Exclusivo Owner (9999): acesso das contas.')
);

$dashPermLevel = (int)$admin_panel->getPermissionLevel();
$dashRoleName = AdminPanel::getAccountAccessLabel($dashPermLevel, $admin_panel->isOwner());

$main_content .= '<div class="admin-dashboard-tibia">';

// Cabeçalho de boas-vindas com ornamentos do site
$main_content .= '<div class="admin-tibia-welcome">
	<img src="' . $layout_name . '/images/content/headline-bracer-left.gif" alt="">
	<div class="admin-tibia-welcome-text">
		<strong>Visão Geral do Servidor &bull; Perfil: ' . htmlspecialchars($dashRoleName) . ' (' . $dashPermLevel . ')</strong>
		<span>Bem-vindo, ' . htmlspecialchars($account_logged->getName()) . '. Você tem acesso aos módulos liberados para o nível ' . htmlspecialchars($dashRoleName) . '.</span>
	</div>
	<img src="' . $layout_name . '/images/content/headline-bracer-right.gif" alt="">
</div>';

// Indicadores principais (KPIs)
$main_content .= '<div class="admin-stat-grid">
	<article class="admin-stat-card">
		<div class="admin-stat-icon green"><img src="' . $layout_name . '/images/menu/green-light.gif" alt=""></div>
		<div><span>Jogadores online</span><strong>' . $playersOnlineCount . '</strong></div>
	</article>
	<article class="admin-stat-card">
		<div class="admin-stat-icon blue"><img src="' . $layout_name . '/images/menu/icon-account.gif" alt=""></div>
		<div><span>Total de contas</span><strong>' . (int)(isset($stats['total_accounts']) ? $stats['total_accounts'] : 0) . '</strong></div>
	</article>
	<article class="admin-stat-card">
		<div class="admin-stat-icon gold"><img src="' . $layout_name . '/images/menu/icon-community.gif" alt=""></div>
		<div><span>Personagens</span><strong>' . (int)(isset($stats['total_characters']) ? $stats['total_characters'] : 0) . '</strong></div>
	</article>
	<article class="admin-stat-card">
		<div class="admin-stat-icon red"><img src="' . $layout_name . '/images/content/attentionsign.gif" alt=""></div>
		<div><span>Bans ativos</span><strong>' . (int)(isset($stats['active_bans']) ? $stats['active_bans'] : 0) . '</strong></div>
	</article>
</div>';

// Grid principal: Acesso rápido aos módulos + Estado dos serviços
$main_content .= '<div class="admin-dashboard-grid">
	<div class="TableContainer admin-panel-wide">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<div class="Text">Módulos Disponíveis</div>
				<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<div class="InnerTableContainer">
			<div class="admin-action-grid">';

foreach($accessible_modules as $module_key => $module_info)
{
	if($module_key === 'dashboard')
		continue;
	$meta = isset($moduleCards[$module_key]) ? $moduleCards[$module_key] : array('group' => 'Módulo', 'icon' => 'images/content/bullet.gif', 'desc' => 'Acessar módulo');
	$main_content .= '<a class="admin-action-item" href="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($module_key) . '">
		<span class="admin-action-icon"><img src="' . $layout_name . '/' . htmlspecialchars($meta['icon']) . '" alt=""></span>
		<span class="admin-action-copy">
			<small class="admin-action-group">' . htmlspecialchars($meta['group']) . '</small>
			<strong>' . htmlspecialchars($module_info['name']) . '</strong>
			<small>' . htmlspecialchars($meta['desc']) . '</small>
		</span>
	</a>';
}

$main_content .= '</div>
		</div>
	</div>

	<div class="TableContainer">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<div class="Text">Estado dos Serviços</div>
				<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<div class="InnerTableContainer">
			<table class="TableContent" width="100%">
				<tr class="Odd">
					<td><img src="' . $layout_name . '/images/menu/green-light.gif" alt="" class="admin-inline-icon"> <strong>Website</strong></td>
					<td align="right"><span class="status-success">Online</span></td>
				</tr>
				<tr class="Even">
					<td><img src="' . $layout_name . '/images/menu/green-light.gif" alt="" class="admin-inline-icon"> <strong>Banco de Dados</strong></td>
					<td align="right"><span class="status-success">Conectado</span></td>
				</tr>
				<tr class="Odd">
					<td><img src="' . $layout_name . '/images/menu/' . ($serverOnline ? 'green-light.gif' : 'icon-support.gif') . '" alt="" class="admin-inline-icon"> <strong>Servidor do Jogo</strong></td>
					<td align="right">' . ($serverOnline ? '<span class="status-success">Online (' . $playersOnlineCount . ')</span>' : '<span class="status-error">Offline</span>') . '</td>
				</tr>
				<tr class="Even">
					<td><img src="' . $layout_name . '/images/menu/bicon-events.gif" alt="" class="admin-inline-icon"> <strong>Evento Sazonal</strong></td>
					<td align="right">' . ($activeSeasonal ? '<span class="status-success">' . htmlspecialchars($activeSeasonal['info']['name']) . '</span>' : '<span class="admin-muted">Nenhum ativo</span>') . '</td>
				</tr>
			</table>
		</div>
	</div>
</div>';

if($canViewAudit)
{
// Tabela de atividades recentes no padrão Tibiacom
$main_content .= '<div class="TableContainer" style="margin-top: 14px;">
	<div class="CaptionContainer">
		<div class="CaptionInnerContainer">
			<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
			<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
			<div class="Text admin-nav-caption-row">
				<span>Atividades Recentes (Auditoria)</span>
				<a class="admin-caption-link" href="?subtopic=adminpanel&amp;admin_module=audit_logs">Ver histórico completo &raquo;</a>
			</div>
			<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
			<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
			<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
		</div>
	</div>
	<div class="InnerTableContainer">
		<div class="admin-table-wrap">
			<table class="TableContent admin-tibia-table" width="100%">
				<thead>
					<tr class="LabelH">
						<td>Administrador</td>
						<td>Ação</td>
						<td>Detalhes</td>
						<td>Data</td>
						<td align="center">Status</td>
					</tr>
				</thead>
				<tbody>';

if(!empty($audit_logs))
{
	$rowIdx = 0;
	foreach($audit_logs as $log)
	{
		$rowClass = ($rowIdx++ % 2 === 0) ? 'Odd' : 'Even';
		$status = $log['success'] ? '<span class="status-success">Sucesso</span>' : '<span class="status-error">Erro</span>';
		$main_content .= '<tr class="' . $rowClass . '">
			<td><strong>' . htmlspecialchars($log['admin_name']) . '</strong></td>
			<td><code>' . htmlspecialchars($log['action']) . '</code></td>
			<td>' . htmlspecialchars(mb_substr($log['details'], 0, 75)) . '</td>
			<td>' . htmlspecialchars(date('d/m/Y H:i', strtotime($log['created_at']))) . '</td>
			<td align="center">' . $status . '</td>
		</tr>';
	}
}
else
{
	$main_content .= '<tr class="Odd"><td colspan="5" align="center">Nenhuma ação registrada ainda.</td></tr>';
}

$main_content .= '</tbody>
			</table>
		</div>
	</div>
</div>';
}

$main_content .= '</div>';
?>
