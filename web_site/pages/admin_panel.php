<?php
if(!defined('INITIALIZED'))
	exit;

// Admin Panel Dashboard
// Check if user has admin access
if($group_id_of_acc_logged < $config['site']['access_admin_panel'])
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
	$module_names = array();
	foreach($available_modules as $module_key => $module_info)
		$module_names[$module_key] = $module_info['name'];

	$main_content .= '<nav class="admin-module-nav" aria-label="Navegação do painel">
		<a class="admin-module-brand" href="?subtopic=adminpanel&amp;admin_module=dashboard"><span>A</span> Painel Administrativo</a>
		<div class="admin-module-links">';

	foreach($module_names as $module_key => $module_name)
	{
		$active = $admin_module === $module_key ? ' active' : '';
		$main_content .= '<a class="' . $active . '" href="?subtopic=adminpanel&amp;admin_module=' . htmlspecialchars($module_key) . '">' . htmlspecialchars($module_name) . '</a>';
	}

	$main_content .= '</div></nav>';
	include($module_path);
}
else
{
	// Default to dashboard if module not found
	$admin_module = 'dashboard';
	include('pages/admin_panel/dashboard.php');
}
?>
