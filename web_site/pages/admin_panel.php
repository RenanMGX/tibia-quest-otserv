<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel Dashboard
// Check if user has admin panel access (Moderador >= 50, Administrador >= 100, Owner >= 9999)
$min_panel_access = AdminPanel::PERM_MODERATOR;
if($group_id_of_acc_logged < $min_panel_access)
{
	$main_content .= '<h2>Acesso Negado</h2>Você não tem permissão para acessar o painel administrativo.';
	exit;
}

// Initialize admin panel
$admin_panel = new AdminPanel($account_logged);

if(!$admin_panel->isAdmin())
{
	$main_content .= '<h2>Acesso Negado</h2>Você não tem permissão para acessar o painel administrativo.';
	exit;
}

// Handle different admin modules
$admin_module = isset($_REQUEST['admin_module']) ? (string)$_REQUEST['admin_module'] : 'dashboard';

// Security: Validate module name
if(!preg_match('/^[a-z_]+$/', $admin_module))
	$admin_module = 'dashboard';

// Check if module is accessible
if(!$admin_panel->canAccessModule($admin_module))
{
	$main_content .= '<h2>Módulo Não Acessível</h2>Você não tem permissão para acessar este módulo.';
	exit;
}

// Include the appropriate module
$module_path = 'pages/admin_panel/' . $admin_module . '.php';

if(file_exists($module_path))
{
	$available_modules = $admin_panel->getAccessibleModules();
	$module_meta = array(
		'dashboard' => array('group' => 'Geral', 'icon' => 'images/menu/green-light.gif', 'desc' => 'Visão geral do servidor'),
		'accounts' => array('group' => 'Jogadores', 'icon' => 'images/menu/icon-account.gif', 'desc' => 'Contas, VIP e banimentos'),
		'character_management' => array('group' => 'Jogadores', 'icon' => 'images/menu/icon-community.gif', 'desc' => 'Personagens e atributos'),
		'player_inventory' => array('group' => 'Jogadores', 'icon' => 'images/menu/icon-shops.gif', 'desc' => 'Ver, alterar ou apagar itens equipados e da bag (kick automático)'),
		'staff_management' => array('group' => 'Equipe', 'icon' => 'images/menu/icon-support.gif', 'desc' => 'GMs, Gods e cargos'),
		'tutors' => array('group' => 'Equipe', 'icon' => 'images/menu/icon-library.gif', 'desc' => 'Tutores e histórico'),
		'news' => array('group' => 'Conteúdo', 'icon' => 'images/menu/icon-news.gif', 'desc' => 'Notícias e anúncios'),
		'item_search' => array('group' => 'Conteúdo', 'icon' => 'images/menu/icon-shops.gif', 'desc' => 'Catálogo de itens'),
		'seasonal_events' => array('group' => 'Servidor', 'icon' => 'images/menu/bicon-events.gif', 'desc' => 'Natal, Ano Novo e temas'),
		'server_systems' => array('group' => 'Servidor', 'icon' => 'images/menu/quests.png', 'desc' => 'Sistemas e reinício'),
		'server_commands' => array('group' => 'Servidor', 'icon' => 'images/content/info.gif', 'desc' => 'Salvar, limpar mapa, reload e comandos'),
		'audit_logs' => array('group' => 'Segurança', 'icon' => 'images/content/scroll.gif', 'desc' => 'Logs de auditoria'),
		'permissions' => array('group' => 'Segurança', 'icon' => 'images/content/attentionsign.gif', 'desc' => 'Níveis de acesso')
	);

	$current_module_name = isset($available_modules[$admin_module]) ? $available_modules[$admin_module]['name'] : 'Dashboard';
	$current_meta = isset($module_meta[$admin_module]) ? $module_meta[$admin_module] : array('group' => 'Geral', 'icon' => 'images/content/info.gif', 'desc' => '');
	$perm_level = (int)$admin_panel->getPermissionLevel();
	$perm_label = AdminPanel::getAccountAccessLabel($perm_level, $admin_panel->isOwner());
	$online_count = isset($config['status']['serverStatus_online']) && $config['status']['serverStatus_online'] == 1 ? (int)$config['status']['serverStatus_players'] : 0;
	$server_is_online = isset($config['status']['serverStatus_online']) && $config['status']['serverStatus_online'] == 1;

	$main_content .= '<div class="admin-tibia-shell">';

	// Cabeçalho principal estilo Tibiacom
	$main_content .= '<div class="admin-tibia-topbar">
		<div class="admin-tibia-brand">
			<img src="' . $layout_name . '/images/content/ornament.gif" alt="" class="admin-tibia-ornament">
			<div>
				<div class="admin-tibia-title">
					<img src="' . $layout_name . '/images/menu/icon-support.gif" alt="">
					<span>Painel Administrativo</span>
				</div>
				<div class="admin-tibia-breadcrumb">
					<a href="?subtopic=adminpanel&amp;admin_module=dashboard">Central</a>
					<span>&rsaquo;</span>
					<span>' . htmlspecialchars($current_meta['group']) . '</span>
					<span>&rsaquo;</span>
					<strong>' . htmlspecialchars($current_module_name) . '</strong>
				</div>
			</div>
		</div>
		<div class="admin-tibia-meta">
			<span class="admin-tibia-pill ' . ($server_is_online ? 'is-online' : 'is-offline') . '">
				<img src="' . $layout_name . '/images/menu/green-light.gif" alt="">
				' . ($server_is_online ? 'Servidor Online (' . $online_count . ')' : 'Servidor Offline') . '
			</span>
			<span class="admin-tibia-pill is-user">
				<img src="' . $layout_name . '/images/menu/icon-account.gif" alt="">
				' . htmlspecialchars($account_logged->getName()) . ' &bull; ' . htmlspecialchars($perm_label) . '
			</span>
			<a class="admin-tibia-pill is-link" href="?subtopic=accountmanagement">Minha Conta</a>
		</div>
	</div>';

	// Navegação única, dinâmica e agrupada com ícones do site
	$main_content .= '<nav class="TableContainer admin-tibia-navbox" aria-label="Navegação do painel administrativo">
		<div class="CaptionContainer">
			<div class="CaptionInnerContainer">
				<span class="CaptionEdgeLeftTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightTop" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionBorderTop" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionVerticalLeft" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<div class="Text admin-nav-caption-row">
					<span>Navegação Rápida</span>
					<div class="admin-nav-tools">
						<input type="search" id="adminQuickJump" class="admin-nav-search" placeholder="Filtrar módulo..." aria-label="Filtrar módulo do painel">
						<select id="adminMobileSelect" class="admin-nav-select" aria-label="Selecionar módulo">';
	foreach($available_modules as $m_key => $m_info)
	{
		$sel = $admin_module === $m_key ? ' selected' : '';
		$main_content .= '<option value="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($m_key) . '"' . $sel . '>' . htmlspecialchars($m_info['name']) . '</option>';
	}
	$main_content .= '</select>
					</div>
				</div>
				<span class="CaptionVerticalRight" style="background-image:url(' . $layout_name . '/images/content/box-frame-vertical.gif);"></span>
				<span class="CaptionBorderBottom" style="background-image:url(' . $layout_name . '/images/content/table-headline-border.gif);"></span>
				<span class="CaptionEdgeLeftBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
				<span class="CaptionEdgeRightBottom" style="background-image:url(' . $layout_name . '/images/content/box-frame-edge.gif);"></span>
			</div>
		</div>
		<div class="admin-tibia-tabs" id="adminNavTabs">';

	foreach($available_modules as $module_key => $module_info)
	{
		$active = $admin_module === $module_key ? ' active' : '';
		$meta = isset($module_meta[$module_key]) ? $module_meta[$module_key] : array('group' => 'Geral', 'icon' => 'images/content/bullet.gif', 'desc' => '');
		$main_content .= '<a class="admin-tibia-tab' . $active . '" data-module-name="' . htmlspecialchars(strtolower($module_info['name'] . ' ' . $meta['group'] . ' ' . $meta['desc'])) . '" href="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($module_key) . '" title="' . htmlspecialchars($meta['desc']) . '">
			<img src="' . $layout_name . '/' . htmlspecialchars($meta['icon']) . '" alt="">
			<span>' . htmlspecialchars($module_info['name']) . '</span>
		</a>';
	}

	$main_content .= '</div></nav>';
	$main_content .= '<div class="admin-tibia-body">';
	include($module_path);
	$main_content .= '</div></div>';
}
else
{
	// Default to dashboard if module not found
	$admin_module = 'dashboard';
	include('pages/admin_panel/dashboard.php');
}
?>
